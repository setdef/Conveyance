# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../typescript"
require "conveyance/ruby/tools"
require "conveyance/javascript"
require "stringio"
require "tmpdir"

# Runs on projects whose settings leave files alone, as people and CI jobs have them.
class LeaveTest < Minitest::Test
  # Vendored code with what stops a run elsewhere, and signatures that a tool writes
  # again, with copies of the comments.
  LEFT = {
    "lib/shop/vendor/money.rb" => "# Vendored.\nmodule Shop\n  # Adds.\n  def add = 1\n\n  # brakeman:ignore\n  def sum = 2\nend\n",
    "lib/shop/vendor/template.rb" => "class <%= name %>\n",
    "lib/shop/vendor/latin.rb" => "# Caf\xE9\n".b,
    "lib/shop/[old].rb" => "# Was here.\nclass Old\nend\n",
    "sig/generated/refund.rbs" => "# Gives it back.\nclass Refund\n  # Pays.\n  def pay: () -> Integer\nend\n",
    "sig/generated/broken.rbs" => "class\n",
  }.freeze

  PROJECT = {
    "lib/shop.rb" => "# Sells.\nmodule Shop\nend\n",
    "lib/refund.rb" => "class Refund\n  # Pays.\n  def pay = 1\nend\n",
    "sig/shop.rbs" => "module Shop\nend\n",
    "sig/generated/shop.rbs" => "module Shop\nend\n",
  }.merge(LEFT).freeze

  LEAVE = %(leave "lib/shop/vendor" "lib/shop/[old].rb" "sig/generated" "sig/not there yet"\n)

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "shop")
    keep(PROJECT)
    settle("move { rdoc as=markdown }\n#{LEAVE}")
  end

  def teardown = FileUtils.remove_entry(@folder)

  def keep(files)
    files.each do |file, text|
      path = File.join(@root, file)
      FileUtils.mkdir_p(File.dirname(path))
      File.binwrite(path, text)
    end
  end

  def read(file) = File.binread(File.join(@root, file))

  def settle(text) = keep(".config/conveyance/config.kdl" => text)

  # The status and both streams of a command line.
  def run_of(*words)
    out = StringIO.new
    err = StringIO.new
    kinds = Conveyance::Kinds.new(all: [Conveyance::Ruby::Kind.new, Conveyance::JavaScript::Kind.new])
    session = Conveyance::Session.new(console: Conveyance::Console.new(out:, err:), kinds:, current: @root, prompt: nil)
    [Conveyance::CommandLine.new(words).request.answer(session), out.string, err.string]
  end

  MOVED = "lib/shop.rb:1: Shop -> sig/shop.rbs:1\n"

  PASSES = [0, "", "conveyance: every doc comment is on its declaration\n"].freeze

  def assert_left_as_it_was = LEFT.each { |file, text| assert_equal text.b, read(file), file }

  def test_moves_the_rest_and_passes_the_check_without_changing_what_is_left_alone
    assert_equal [0, MOVED, "conveyance: moved 1 doc comment\n"], run_of("move")
    assert_left_as_it_was
    assert_equal "class Refund\n  # Pays.\n  def pay = 1\nend\n", read("lib/refund.rb")
    assert_equal PASSES, run_of("check")
  end

  def test_a_run_about_what_is_left_alone_changes_nothing
    assert_equal [0, "", "conveyance: every doc comment that --only names is on its declaration\n"], run_of("check", "--only", "lib/shop/vendor/money.rb", "sig/generated", "lib/shop/[old].rb", "lib/refund.rb")
    assert_left_as_it_was
  end

  def test_the_whole_project_can_be_one_folder_with_installed_gems
    keep("vendor/bundle/gems/till/lib/till.rb" => "# Pays.\nclass Till\nend\n", "vendor/bundle/gems/till/templates/a.rb" => "<%= a %>\n")
    File.symlink(@folder, File.join(@root, "vendor/bundle/outside"))
    settle(%(move { rdoc as=markdown { from "."; }; }\nleave "vendor" "lib/shop/vendor" "lib/shop/[old].rb" "sig/generated"\n))

    status, out, err = run_of("check")

    assert_equal [1, "lib/shop.rb:1: Shop -> sig/shop.rbs:1\n"], [status, out], err
  end

  def test_counts_for_a_file_that_a_link_leads_to
    File.symlink("shop/vendor/money.rb", File.join(@root, "lib/money.rb"))
    File.symlink("shop/vendor", File.join(@root, "lib/third"))

    assert_equal [0, MOVED, "conveyance: moved 1 doc comment\n"], run_of("move")
    assert_left_as_it_was
  end

  def test_says_what_is_wrong_with_a_path_before_anything_moves
    settle(%(move { rdoc as=markdown }\nleave "../elsewhere" "/tmp"\n))
    settings = Conveyance::Settings::FILE

    assert_equal [2, "", <<~LINES], run_of("move")
      #{settings}: ../elsewhere leads out of the project. Name a file or folder in it.
      #{settings}: "/tmp" isn't a path from the project's root. Name a file or folder in the project.
      conveyance: changed no file: 2 problems, and this version moves doc comments only once every problem is solved
    LINES
    assert_equal PROJECT.fetch("lib/shop.rb"), read("lib/shop.rb")
  end

  # No folder of JavaScript's has to be there, so these are read another way.
  def test_says_what_is_wrong_with_a_path_in_a_project_of_javascript_alone
    keep("package.json" => "{}\n")
    settle(%(move { jsdoc }\nleave "../elsewhere"\n))

    assert_equal [2, "", <<~LINES], run_of("move")
      #{Conveyance::Settings::FILE}: ../elsewhere leads out of the project. Name a file or folder in it.
      conveyance: changed no file: 1 problem, and this version moves doc comments only once every problem is solved
    LINES
  end

  WEB = {
    "package.json" => "{}\n",
    "lib/till.js" => "/** Pays. */\nexport class Till {}\n",
    "lib/till.d.ts" => "export class Till {}\n",
    "lib/vendor/a.js" => "/** Theirs. */\nexport class Theirs {}\nexport class (\n",
    "lib/vendor/a.d.ts" => "export class Theirs {}\n",
    "lib/made.js" => "/** Made. */\nexport class Made {}\n",
    "types/made.d.ts" => "export class Made {}\n",
  }.freeze

  def test_holds_for_javascripts_comments_too
    keep(WEB)
    FileUtils.mkdir_p(File.join(@root, "node_modules"))
    File.symlink(PinnedTypeScript::SIX.path, File.join(@root, "node_modules", "typescript"))
    File.symlink("../types/made.d.ts", File.join(@root, "lib/made.d.ts"))
    settle(%(move { jsdoc }\nleave "lib/vendor" "types"\n))

    assert_equal [0, "lib/till.js:1: Till -> lib/till.d.ts:1\n", "conveyance: moved 1 doc comment\n"], run_of("move")
    WEB.except("lib/till.js", "lib/till.d.ts").each { |file, text| assert_equal text, read(file), file }
    assert_equal PASSES, run_of("check")
  end
end
