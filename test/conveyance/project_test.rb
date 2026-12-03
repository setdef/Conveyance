# frozen_string_literal: true

require_relative "../test_helper"
require "tmpdir"
require "fileutils"

module Conveyance
  class ProjectTest < Minitest::Test
    def setup
      @base = Dir.mktmpdir
      @repository = File.join(@base, "shop")
      FileUtils.mkdir_p(File.join(@repository, ".git"))
    end

    def teardown
      FileUtils.remove_entry(@base)
    end

    def test_finds_the_start_folder_when_it_holds_lib_and_sig
      make("shop/lib", "shop/sig")

      assert_equal @repository, Project.find(@repository).root
    end

    def test_finds_the_nearest_folder_above_the_start_folder
      make("shop/lib", "shop/sig", "shop/lib/shop")

      assert_equal @repository, Project.find(File.join(@repository, "lib", "shop")).root
    end

    def test_prefers_the_nearer_of_two_projects
      make("shop/lib", "shop/sig", "shop/gems/tax/lib", "shop/gems/tax/sig", "shop/gems/tax/lib/tax")
      tax = File.join(@repository, "gems", "tax")

      assert_equal tax, Project.find(File.join(tax, "lib", "tax")).root
    end

    def test_skips_a_folder_that_holds_only_lib
      make("shop/lib", "shop/app")

      error = assert_raises(Project::NotFound) { Project.find(File.join(@repository, "app")) }
      assert_equal "no folder from #{File.join(@repository, 'app')} up to #{@repository} holds both lib/ and sig/", error.message
    end

    def test_says_where_it_looked_when_the_start_folder_is_the_repository_root
      error = assert_raises(Project::NotFound) { Project.find(@repository) }
      assert_equal "no folder from #{@repository} up to #{@repository} holds both lib/ and sig/", error.message
    end

    def test_stops_at_the_repository_root
      make("lib", "sig", "shop/app")

      assert_raises(Project::NotFound) { Project.find(File.join(@repository, "app")) }
    end

    def test_treats_a_git_file_as_the_repository_root
      FileUtils.rm_rf(File.join(@repository, ".git"))
      File.write(File.join(@repository, ".git"), "gitdir: elsewhere\n")
      make("lib", "sig", "shop/app")

      assert_raises(Project::NotFound) { Project.find(File.join(@repository, "app")) }
    end

    def test_looks_above_the_start_folder_when_no_repository_is_in_sight
      outside = File.join(@base, "outside")
      FileUtils.mkdir_p(outside)
      make("lib", "sig")

      assert_equal @base, Project.find(outside).root
    end

    def test_gives_up_at_the_filesystem_root
      error = assert_raises(Project::NotFound) { Project.find(File::SEPARATOR) }
      assert_match(/\Ano folder from \S+ up to \S+ holds both lib\/ and sig\/\z/, error.message)
    end

    def test_raises_for_a_start_folder_that_does_not_exist
      missing = File.join(@base, "missing")

      error = assert_raises(Project::NotFound) { Project.find(missing) }
      assert_equal "#{missing} is not a folder", error.message
    end

    private

    def make(*folders)
      folders.each { |folder| FileUtils.mkdir_p(File.join(@base, folder)) }
    end
  end
end
