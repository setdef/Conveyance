# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "tmpdir"
require "minitest/mock"

class NodeProgramTest < Minitest::Test
  # The same name on every system, as Windows takes no other file for a program.
  NAME = "node.exe"

  def setup
    @folder = Dir.mktmpdir
  end

  def teardown = FileUtils.remove_entry(@folder)

  def program(folder, mode = 0o755)
    path = File.join(@folder, folder, NAME)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, "")
    File.chmod(mode, path)
    path
  end

  def path_among(*folders, name: NAME) = Conveyance::JavaScript::NodeProgram.new(search_path: folders.join(File::PATH_SEPARATOR), name:).path

  def test_finds_the_first_program_with_the_name
    first = program("one")
    program("two")
    FileUtils.mkdir_p(File.join(@folder, "zero", NAME))

    assert_equal first, path_among(*%w[gone zero one two].map { |name| File.join(@folder, name) })
  end

  def test_never_looks_in_the_current_folder
    program("project")

    Dir.chdir(File.join(@folder, "project")) do
      error = assert_raises(Conveyance::Unready) { path_among("", ".", "../project") }

      assert_equal "jsdoc comments are read with Node.js, and there is no node.exe on your PATH. Install Node.js from https://nodejs.org/", error.message
    end
  end

  def test_passes_over_a_file_that_is_no_program
    program("one", 0o644)

    assert_raises(Conveyance::Unready) { path_among(File.join(@folder, "one"), name: "other") }
    File.stub(:executable?, false) { assert_raises(Conveyance::Unready) { path_among(File.join(@folder, "one")) } }
  end

  def test_looks_where_path_says
    installed = Conveyance::JavaScript::NodeProgram.installed

    assert_equal [ENV.fetch("PATH"), "node#{RbConfig::CONFIG['EXEEXT']}"], [installed.search_path, installed.name]
    ENV.stub(:fetch, -> (_name, default) { default }) { assert_equal "", Conveyance::JavaScript::NodeProgram.installed.search_path }
  end
end
