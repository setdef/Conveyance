# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../typescript"
require "conveyance/ruby/tools"
require "stringio"

# Runs in one project with Ruby and JavaScript, as people and CI jobs have them.
class BothLanguagesTest < Minitest::Test
  PROJECT = {
    ".config/conveyance/config.kdl" => "move {\n    rdoc as=markdown\n    jsdoc\n}\n",
    "package.json" => "{}\n",
    "lib/till.rb" => "# Pays +nil+.\nclass Till\nend\n",
    "sig/till.rbs" => "class Till\nend\n",
    "lib/shop/till.js" => "/** Pays `null`. */\nexport class Till {}\n",
    "lib/shop/till.d.ts" => "export class Till {}\n",
  }.freeze

  AFTER = {
    "lib/till.rb" => "class Till\nend\n",
    "sig/till.rbs" => "# Pays `nil`.\nclass Till\nend\n",
    "lib/shop/till.js" => "export class Till {}\n",
    "lib/shop/till.d.ts" => "/** Pays `null`. */\nexport class Till {}\n",
  }.freeze

  MOVES = "lib/shop/till.js:1: Till -> lib/shop/till.d.ts:1\nlib/till.rb:1: Till -> sig/till.rbs:1\n"

  def in_project
    Dir.mktmpdir do |folder|
      @root = File.realpath(folder)
      PROJECT.each do |file, text|
        FileUtils.mkdir_p(File.dirname(File.join(@root, file)))
        File.binwrite(File.join(@root, file), text)
      end
      yield
    end
  end

  # The status and both streams of a command line.
  def run_of(*words)
    out = StringIO.new
    err = StringIO.new
    kinds = Conveyance::Kinds.new(all: [Conveyance::Ruby::Kind.new, Conveyance::JavaScript::Kind.new])
    session = Conveyance::Session.new(console: Conveyance::Console.new(out:, err:), kinds:, current: @root, prompt: nil)
    [Conveyance::CommandLine.new(words).request.answer(session), out.string, err.string]
  end

  def install_typescript
    FileUtils.mkdir_p(File.join(@root, "node_modules"))
    File.symlink(PinnedTypeScript::SIX.path, File.join(@root, "node_modules", "typescript"))
  end

  def test_one_run_moves_the_comments_of_both
    in_project do
      install_typescript

      assert_equal [0, MOVES, "conveyance: moved 2 doc comments\n"], run_of("move")
      assert_equal AFTER, AFTER.keys.to_h { |file| [file, File.binread(File.join(@root, file))] }
      assert_equal 0, run_of("check").first
    end
  end

  def test_a_job_without_what_javascript_needs_can_check_ruby_alone
    in_project do
      assert_equal [1, MOVES.lines.last, "conveyance: 1 doc comment would move\n"], run_of("check", "rdoc")

      status, out, err = run_of("check")

      assert_equal [2, ""], [status, out]
      assert_match(/\Aconveyance: there is no TypeScript .*\nconveyance: changed no file: 1 problem, and this version moves doc comments only once every problem is solved\n\z/, err)
    end
  end
end
