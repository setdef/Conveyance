# frozen_string_literal: true

require_relative "../test_helper"
require "rubygems/package"
require "tmpdir"
require_relative "../../tasks/gem_without_build"

# Each gem here is built as the test runs, and installed with `gem install` of
# this computer's Ruby.
class GemWithoutBuildTest < Minitest::Test
  STOPS = <<~RUBY
    abort "conveyance 1.2.3 wasn't installed. This gem is for computers that conveyance has no build for, and has no app in it."
  RUBY

  # An extconf.rb that lets the install go on.
  GOES_ON = <<~RUBY
    File.write("Makefile", "all install clean:\\n")
  RUBY

  def test_passes_a_gem_that_stops_and_says_that_there_is_no_build
    with_gem(STOPS) { |path| assert_silent { check(path) } }
  end

  def test_fails_a_gem_that_stops_without_saying_so
    with_gem('abort "no"') { |path| assert_fails(/stopped without saying/, path) }
  end

  def test_fails_a_gem_that_installs
    with_gem(GOES_ON) { |path| assert_fails(/installed/, path) }
  end

  def test_fails_a_gem_of_one_platform
    with_gem(STOPS, platform: "x86_64-linux-gnu") { |path| assert_fails(/"x86_64-linux-gnu"/, path) }
  end

  def test_fails_a_gem_of_another_version
    with_gem(STOPS) { |path| assert_fails(/conveyance-1\.2\.4\.gem/, path, version: "1.2.4") }
  end

  private def check(path, version: "1.2.3") = GemWithoutBuild.new(path, version:).check

  private def assert_fails(message, path, **)
    assert_match message, assert_raises(AppCheck::Failure) { check(path, **) }.message
  end

  private def with_gem(script, platform: "ruby")
    specification = Gem::Specification.new do |spec|
      spec.name = "conveyance"
      spec.version = "1.2.3"
      spec.platform = platform
      spec.summary = "A gem for a test"
      spec.authors = ["setdef"]
      spec.files = ["ext/extconf.rb"]
      spec.extensions = ["ext/extconf.rb"]
    end
    Dir.mktmpdir do |folder|
      Dir.chdir(folder) do
        Dir.mkdir("ext")
        File.write("ext/extconf.rb", script)
        built = Gem::DefaultUserInteraction.use_ui(Gem::SilentUI.new) { Gem::Package.build(specification, true) }
        yield File.expand_path(built)
      end
    end
  end
end
