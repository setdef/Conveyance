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

  def all(*names, theirs:)
    Conveyance::JavaScript::Surroundings.new(root: @root, above: [Pathname(@folder).join("work"), Pathname(@folder)], owners: Some.new(paths: theirs)).all(*names)
  end

  def test_has_what_is_in_the_project_and_what_the_owners_have_above_it
    paths = %w[work/shop/lib work/shop/bin work/lib lib bin].map { |path| File.join(@folder, path) }

    assert_empty all("lib", "bin", theirs: paths)
    FileUtils.mkdir_p(paths)

    assert_equal paths, all("lib", "bin", theirs: paths)
    assert_equal [*paths.first(2), paths.last], all("lib", "bin", theirs: [paths.last])
  end

  def test_what_is_beside_the_project_is_not_in_it
    beside = "#{@root}-window"
    FileUtils.mkdir_p(beside)

    assert_empty all("shop-window", theirs: [])
  end

  def test_those_of_a_project_are_this_systems
    found = Conveyance::JavaScript::Surroundings.of(@root)

    assert_equal [@root, Conveyance::JavaScript::Ancestry.of(@root).folders, Conveyance::JavaScript::Owners.trusted_with(@root)], [found.root, found.above, found.owners]
  end
end
