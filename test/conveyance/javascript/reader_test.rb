# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../typescript"
require "tmpdir"
require "minitest/mock"

class ReaderTest < Minitest::Test
  # A program that isn't there.
  class Missing
    def path = raise(Conveyance::Unready, "missing")

    alias facts path
  end

  # A folder to read as if it was TypeScript's.
  def program(folder) = PinnedTypeScript::Installed.new(path: folder)

  # TypeScript that a package manager keeps in some other way.
  Kept = Data.define(:facts)

  SOURCES = Conveyance::Sources.new("a.js" => "export {};\n")

  def reader(...) = PinnedTypeScript::Reader.new(...)

  def test_starts_no_program_without_files
    assert_empty reader(Missing.new, node: Missing.new).answers(Conveyance::Sources.new({}))
  end

  def test_needs_both_programs_for_a_file
    assert_raises(Conveyance::Unready) { reader(PinnedTypeScript::SIX, node: Missing.new).answers(SOURCES) }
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
        [PinnedTypeScript::SIX, PinnedTypeScript::SEVEN].each { |typescript| assert_equal ["a.js"], reader(typescript).answers(SOURCES).map(&:file) }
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
    reader = reader(PinnedTypeScript::SIX, node:)
    3.times { reader.answers(SOURCES) }

    assert_equal 1, node.starts
  end

  def test_answers_about_more_text_than_a_pipe_holds
    text = "// #{'é' * 200_000}\nexport {};\n"

    [PinnedTypeScript::SIX, PinnedTypeScript::SEVEN].each { |typescript| assert_equal [true], reader(typescript).answers(Conveyance::Sources.new("a.js" => text)).map(&:module?) }
  end

  def test_starts_a_library_that_is_in_no_file
    typescript = Kept.new(facts: { folder: "/gone.zip/typescript", library: File.read(File.join(PinnedTypeScript::SIX.path, "lib/typescript.js")), programs: {} })

    assert_equal ["a.js"], reader(typescript).answers(SOURCES).map(&:file)
  end

  def test_no_warning_of_nodes_gets_to_the_person
    library = "process.emitWarning('noise');\n#{File.read(File.join(PinnedTypeScript::SIX.path, 'lib/typescript.js'))}"
    typescript = Kept.new(facts: { folder: "/gone.zip/typescript", library:, programs: {} })

    _out, err = capture_subprocess_io { reader(typescript).answers(SOURCES) }

    assert_empty err
  end

  # Yarn's Plug'n'Play puts the two in folders where neither leads to the other.
  def test_starts_a_program_that_typescript_cannot_find
    Dir.mktmpdir do |folder|
      FileUtils.cp_r(PinnedTypeScript::SEVEN.path, folder)
      facts = { folder: File.join(folder, "typescript"), library: nil, programs: {} }
      programs = Dir[File.join(PinnedTypeScript::SEVEN.path, "../@typescript/*")].to_h { |path| ["@typescript/#{File.basename(path)}", File.realpath(path)] }

      assert_includes assert_raises(Conveyance::Unready) { reader(Kept.new(facts:)).answers(SOURCES) }.message, "Unable to resolve @typescript/typescript-"
      assert_equal ["a.js"], reader(Kept.new(facts: { **facts, programs: })).answers(SOURCES).map(&:file)
    end
  end

  def test_a_program_that_ends_early_is_a_fault
    Dir.mktmpdir do |folder|
      File.write(File.join(folder, "package.json"), '{ "version": "6.0.3" }')
      File.write(File.join(folder, "index.js"), "module.exports = { ScriptTarget: {}, ModuleKind: {}, SyntaxKind: {}, createSourceFile: () => process.exit(1) };")
      error = assert_raises(RuntimeError) { reader(program(folder)).answers(SOURCES) }

      assert_equal "Node.js ended without an answer", error.message
    end
  end

  def test_says_why_typescript_does_not_start
    Dir.mktmpdir do |folder|
      { "6.0.3" => "Cannot find module '#{folder}'", "7.1.2" => "Cannot find module 'typescript/ast'" }.each do |version, reason|
        File.write(File.join(folder, "package.json"), JSON.generate(name: "typescript", version:))
        error = assert_raises(Conveyance::Unready) { reader(program(folder)).answers(SOURCES) }

        assert_operator error.message, :start_with?, "the project's TypeScript doesn't start: #{reason}"
        assert_operator error.message, :end_with?, ". Install the project's packages again on this computer. TypeScript 7 also needs Node.js 20.16 or later"
        refute_includes error.message, "\n"
      end
    end
  end
end
