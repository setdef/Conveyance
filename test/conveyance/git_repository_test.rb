# frozen_string_literal: true

require_relative "../test_helper"
require "tmpdir"

class GitRepositoryTest < Minitest::Test
  def setup
    @folder = File.realpath(Dir.mktmpdir)
    @shop = File.join(@folder, "shop")
    @lib = File.join(@shop, "lib")
    @deep = File.join(@lib, "deep")
    FileUtils.mkdir_p(@deep)
    FileUtils.mkdir(File.join(@folder, ".git"))
  end

  def teardown = FileUtils.remove_entry(@folder)

  def above(folder) = Conveyance::GitRepository.folders_above(folder)

  def test_gives_the_folders_up_to_the_root_of_the_repository_the_nearest_first
    assert_equal [@lib, @shop, @folder], above(@deep)
    assert_empty above(@folder)
  end

  def test_stops_at_the_nearest_repository
    File.write(File.join(@shop, ".git"), "gitdir: elsewhere\n")

    assert_equal [@lib, @shop], above(@deep)
  end
end
