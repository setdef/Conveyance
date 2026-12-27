# frozen_string_literal: true

require_relative "../test_helper"
require "rubygems/package"
require "tmpdir"
require_relative "../../tasks/gem_platform"

class GemPlatformTest < Minitest::Test
  def test_writes_the_platform_as_rubygems_reads_it_and_keeps_the_files
    with_gem("x86_64-linux-musl-gnu") do |path|
      GemPlatform.new(path).normalize

      specification = Gem::Package.new(path).spec

      assert_equal ["x86_64-linux-musl", "x-1.0.0-x86_64-linux-musl.gem"], [specification.original_platform, specification.file_name]
      assert_equal ["exe/x"], Gem::Package.new(path).contents
    end
  end

  # RubyGems before 3.3.21 takes a gem for musl on a system with glibc too,
  # where its command can't run.
  def test_keeps_the_gem_for_musl_from_a_rubygems_that_would_install_it_for_glibc
    with_gem("x86_64-linux-musl-gnu") do |path|
      GemPlatform.new(path).normalize

      requirement = Gem::Package.new(path).spec.required_rubygems_version
      older, first = %w[3.3.20 3.3.21].map { |number| requirement.satisfied_by?(Gem::Version.new(number)) }

      assert_equal [false, true], [older, first]
    end
  end

  def test_lets_every_rubygems_take_the_gems_for_other_systems
    with_gem("arm64-darwin-gnu") do |path|
      GemPlatform.new(path).normalize

      assert_equal Gem::Requirement.default, Gem::Package.new(path).spec.required_rubygems_version
    end
  end

  def test_writes_a_gem_for_musl_that_it_wrote_before_no_second_time
    with_gem("x86_64-linux-musl-gnu") do |path|
      GemPlatform.new(path).normalize
      bytes = File.binread(path)
      GemPlatform.new(path).normalize

      assert_equal bytes, File.binread(path)
    end
  end

  def test_leaves_a_gem_whose_platform_is_written_so
    with_gem("arm64-darwin") do |path|
      bytes = File.binread(path)
      GemPlatform.new(path).normalize

      assert_equal bytes, File.binread(path)
    end
  end

  private def with_gem(platform)
    specification = Gem::Specification.new do |spec|
      spec.name = "x"
      spec.version = "1.0.0"
      spec.platform = platform
      spec.summary = "x"
      spec.authors = ["x"]
      spec.files = ["exe/x"]
    end
    Dir.mktmpdir do |folder|
      Dir.chdir(folder) do
        Dir.mkdir("exe")
        File.write("exe/x", "")
        Gem::DefaultUserInteraction.use_ui(Gem::SilentUI.new) { yield File.expand_path(Gem::Package.build(specification, true)) }
      end
    end
  end
end
