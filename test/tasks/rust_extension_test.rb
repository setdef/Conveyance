# frozen_string_literal: true

require_relative "../test_helper"
require "json"
require_relative "../../tasks/rust_extension"

class RustExtensionTest < Minitest::Test
  # Stands in for Cargo, with an extension that links a and, on Windows alone, w.
  # b is for its build.
  CARGO = lambda do |command, *words|
    raise "unlocked" unless words.include?("--locked")

    windows = words.any? { it.include?("windows") }
    names = ["a", *("w" if windows)]
    next ["own v0.1.0 (/x/ext/own)", *names.map { "#{it} v1.0.0" }, "a v1.0.0 (*)"].join("\n") if command == "tree"

    packages = ["own", "b", *names].map do |name|
      { "id" => name, "name" => name, "version" => (name == "own") ? "0.1.0" : "1.0.0", "license" => "MIT", "authors" => [], "manifest_path" => "/x/#{name}/Cargo.toml" }
    end
    JSON.generate("packages" => packages, "resolve" => { "root" => "own" })
  end

  def test_has_each_library_that_the_extension_links_on_any_platform_once
    assert_equal ["a 1.0.0", "w 1.0.0"], RustExtension.new("/x/ext/own/Cargo.toml", cargo: CARGO).libraries.map(&:to_s)
  end

  def test_knows_the_target_of_each_platform_that_a_release_has
    platforms = File.read(File.expand_path("../../fledge.kdl", __dir__), encoding: Encoding::UTF_8)[/^ +platforms (.+)$/, 1].split

    assert_equal platforms.sort, RustExtension::TARGETS.keys.sort
  end

  def test_each_supplied_license_is_there
    RustExtension::SUPPLIED.each_value { |file| assert_path_exists File.expand_path("../../tasks/notices/#{file}", __dir__) }
  end
end
