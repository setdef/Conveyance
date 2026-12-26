# frozen_string_literal: true

require_relative "../test_helper"
require "tmpdir"

class SelectionTest < Minitest::Test
  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "shop")
    FileUtils.mkdir_p(File.join(@root, "lib", "shop"))
    FileUtils.mkdir_p(File.join(@root, "sig"))
    %w[lib/a.rb lib/shop/b.rb sig/a.rbs].each { |file| File.write(File.join(@root, file), "") }
  end

  def teardown = FileUtils.remove_entry(@folder)

  def selected(*paths, from: @root)
    selection = Conveyance::Selection.new(paths, root: @root, from:)
    %w[lib/a.rb lib/shop/b.rb sig/a.rbs].select { |file| selection.include?(file) }
  end

  def refusal(path) = assert_raises(Conveyance::Unready) { selected(path) }.message

  def test_takes_files_and_folders
    assert_equal ["lib/a.rb"], selected("lib/a.rb")
    assert_equal ["lib/a.rb", "lib/shop/b.rb"], selected("lib/")
    assert_equal ["lib/shop/b.rb", "sig/a.rbs"], selected("sig/a.rbs", "lib/shop")
  end

  def test_takes_each_path_from_the_folder_given
    assert_equal ["lib/shop/b.rb"], selected("b.rb", from: File.join(@root, "lib", "shop"))
    assert_equal ["sig/a.rbs"], selected("../../sig", from: File.join(@root, "lib", "shop"))
    assert_equal ["lib/a.rb"], selected(File.join(@root, "lib", "a.rb"), from: @folder)
  end

  def test_a_folder_that_holds_the_project_takes_all_of_it
    assert_equal ["lib/a.rb", "lib/shop/b.rb", "sig/a.rbs"], selected("..")
  end

  def test_passes_over_what_is_not_in_the_project
    File.write(File.join(@folder, "notes.md"), "")

    assert_empty selected("../notes.md")
  end

  def test_takes_a_link_for_what_it_leads_to
    File.symlink(File.join(@root, "lib", "shop"), File.join(@folder, "link"))

    assert_equal ["lib/shop/b.rb"], selected(File.join(@folder, "link"))
  end

  # The system's own words differ from one system to another.
  def words(path)
    error = assert_raises(SystemCallError) { File.stat(File.join(@root, path)) }
    SystemCallError.new(nil, error.errno).message
  end

  def test_refuses_a_path_that_is_not_there
    File.symlink("loop", File.join(@root, "loop"))

    ["lib/gone.rb", "lib/a.rb/b", "loop"].each { |path| assert_equal "--only can't find #{path}: #{words(path)}", refusal(path) }
  end

  def test_says_what_its_files_are
    assert_equal " that --only names", Conveyance::Selection.new(["lib"], root: @root, from: @root).to_s
    assert_equal ["", true], [Conveyance::WholeProject.new.to_s, Conveyance::WholeProject.new.include?("lib/a.rb")]
  end
end
