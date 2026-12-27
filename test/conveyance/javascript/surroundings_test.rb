# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"
require "tmpdir"

class SurroundingsTest < Minitest::Test
  # Those that own what is in the paths, whoever that is.
  Some = Data.define(:paths) do
    def own?(path) = paths.include?(path)
  end

  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @root = File.join(@folder, "work/shop")
    FileUtils.mkdir_p(@root)
  end

  def teardown = FileUtils.remove_entry(@folder)

  def all(name, root: @root, theirs: [], shared_drives: false)
    Conveyance::JavaScript::Surroundings.new(root:, owners: Some.new(paths: theirs), shared_drives:).all(name)
  end

  def test_has_what_the_owners_have_above_the_project_the_nearest_first
    above = ["work/lib", "lib"].map { |path| File.join(@folder, path) }

    assert_equal [File.join(@root, "lib")], all("lib", theirs: above)
    FileUtils.mkdir_p(above)

    assert_equal [File.join(@root, "lib"), *above], all("lib", theirs: above)
    assert_equal [File.join(@root, "lib"), above.last], all("lib", theirs: [above.last])
  end

  def test_passes_over_the_root_of_a_shared_drive_above_the_project
    top = Pathname(@root).ascend.to_a.last
    name = top.children.find(&:directory?).basename.to_s
    root = File.join(top, "shop")
    theirs = [File.join(top, name)]

    assert_equal [File.join(root, name), *theirs], all(name, root:, theirs:)
    assert_equal [File.join(root, name)], all(name, root:, theirs:, shared_drives: true)
  end

  def test_those_of_a_project_are_this_systems
    found = Conveyance::JavaScript::Surroundings.of(@root)

    assert_equal [@root, Conveyance::JavaScript::Owners.trusted_with(@root), Gem.win_platform?], [found.root, found.owners, found.shared_drives]
  end
end
