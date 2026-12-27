# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"
require "tmpdir"

class DoxygenScratchTest < Minitest::Test
  def setup
    @root = Dir.mktmpdir
  end

  def teardown = FileUtils.remove_entry(@root)

  def scratch = Conveyance::Doxygen::Scratch.new(root: @root)

  def test_the_folder_is_in_the_project_and_git_passes_over_it
    answer = scratch.open do |workplace|
      folder, = Dir.children(@root)

      assert_match(/\A\.conveyance/, folder)
      assert_equal "*\n", File.binread(File.join(@root, folder, ".gitignore"))
      workplace.write({ "f0.c" => "" }, {})

      assert_path_exists File.join(@root, folder, "f0.c")
      "read"
    end

    assert_equal "read", answer
    assert_empty Dir.children(@root)
  end

  def test_the_folder_goes_when_something_raises
    assert_raises(Interrupt) { scratch.open { raise Interrupt } }
    assert_empty Dir.children(@root)
  end

  def test_says_why_it_cannot_be_made
    gone = Conveyance::Doxygen::Scratch.new(root: File.join(@root, "gone"))
    error = assert_raises(Conveyance::Unready) { gone.open { flunk } }

    assert_equal "Doxygen reads a copy of the project's files, for which Conveyance makes a folder in the project while it runs, and that failed: No such file or directory. Fix that", error.message
  end
end
