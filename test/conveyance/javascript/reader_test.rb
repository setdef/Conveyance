# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../typescript"
require "tmpdir"
require "minitest/mock"

class ReaderTest < Minitest::Test
  # A program that isn't there.
  class Missing
    def path = raise(Conveyance::Unready, "missing")
  end

  # A folder to read as if it was TypeScript's.
  Program = Data.define(:path)

  SOURCES = Conveyance::Sources.new("a.js" => "export {};\n")

  def reader(...) = PinnedTypeScript::Reader.new(...)

  def test_starts_no_program_without_files
    assert_empty reader(Missing.new, node: Missing.new).answers(Conveyance::Sources.new({}))
  end

  def test_needs_both_programs_for_a_file
    assert_raises(Conveyance::Unready) { reader(PinnedTypeScript, node: Missing.new).answers(SOURCES) }
    assert_raises(Conveyance::Unready) { reader(Missing.new).answers(SOURCES) }
  end

  def test_runs_nothing_that_the_environment_names
    Dir.mktmpdir do |folder|
      evidence = File.join(folder, "ran")
      script = File.join(folder, "script.cjs")
      File.write(script, "require('fs').writeFileSync(#{evidence.to_json}, '')")
      variables = { "NODE_OPTIONS" => "--require #{script.to_json}", "TS_ETW_MODULE_PATH" => script }
      ENV.stub(:keys, ENV.keys + variables.keys) do
        variables.each { |name, value| ENV[name] = value }
        assert_equal ["a.js"], reader(PinnedTypeScript).answers(SOURCES).map(&:file)
      ensure
        variables.each_key { |name| ENV.delete(name) }
      end

      refute_path_exists evidence
    end
  end

  # Node.js, which counts how often it is looked for to be started.
  class Counted
    attr_reader :starts

    def path
      @starts = @starts.to_i + 1
      Conveyance::JavaScript::NodeProgram.installed.path
    end
  end

  def test_one_node_answers_every_question
    node = Counted.new
    reader = reader(PinnedTypeScript, node:)
    3.times { reader.answers(SOURCES) }

    assert_equal 1, node.starts
  end

  def test_answers_about_more_text_than_a_pipe_holds
    text = "// #{'é' * 200_000}\nexport {};\n"

    assert_equal [true], reader(PinnedTypeScript).answers(Conveyance::Sources.new("a.js" => text)).map(&:module?)
  end

  def test_a_program_that_ends_early_is_a_fault
    Dir.mktmpdir do |folder|
      File.write(File.join(folder, "index.js"), "process.stdin.on('data', () => process.exit(1)); module.exports = { ScriptTarget: {}, ModuleKind: {}, SyntaxKind: {} };")
      error = assert_raises(RuntimeError) { reader(Program.new(path: folder)).answers(SOURCES) }

      assert_equal "Node.js ended without an answer", error.message
    end
  end
end
