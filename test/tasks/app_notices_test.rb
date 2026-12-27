# frozen_string_literal: true

require_relative "../test_helper"
require "fileutils"
require "json"
require "tmpdir"
require_relative "../../tasks/app_notices"

class AppNoticesTest < Minitest::Test
  COMMIT = "0123456789" * 4

  LOCK = <<~LOCK
    GIT
      remote: https://example.com/x
      revision: abc
      specs:
        git-gem (0.1.0)

    PLATFORMS
      ruby

    DEPENDENCIES
      git-gem!
  LOCK

  NOTICES = <<~TEXT
    Rust's standard library, commit #{COMMIT}
    git-gem 0.1.0
    added 1.0.0
    regex-syntax 0.8.12
  TEXT

  EXTENSION = "\0/x/registry/src/index-1/regex-syntax-0.8.12/src/a.rs\0/rustc/#{COMMIT}/library/std\0GCC: (GNU) 14\0".b

  def test_passes_an_app_whose_notices_are_for_all_that_is_in_it
    with_app { |app| assert_nil AppNotices.new(app).check }
  end

  def test_finds_the_ruby_of_an_app_for_windows
    with_app(ruby: "ruby/lib") do |app|
      assert_nil AppNotices.new(app).check
      File.write(File.join(app, "app/notices/LICENSE-DEPENDENCIES.txt"), "")

      assert_lacks app, "added 1.0.0; git-gem 0.1.0; regex-syntax 0.8.12; Rust's standard library, commit #{COMMIT}"
    end
  end

  def test_names_each_gem_and_library_that_the_notices_leave_out
    ["added 1.0.0", "git-gem 0.1.0", "regex-syntax 0.8.12", "Rust's standard library, commit #{COMMIT}"].each do |work|
      with_app(notices: NOTICES.sub("#{work}\n", "")) { |app| assert_lacks app, work }
    end
  end

  def test_a_notice_for_another_version_is_none
    with_app(notices: NOTICES.sub("0.8.12", "0.8.11")) { |app| assert_lacks app, "regex-syntax 0.8.12" }
  end

  def test_names_rusts_library_when_the_file_with_its_notices_is_gone
    with_app do |app|
      File.delete(File.join(app, "app/notices/LICENSE-RUST.html"))

      assert_lacks app, "Rust's standard library, commit #{COMMIT}"
    end
  end

  def test_names_what_a_compiler_added_when_the_notices_of_ruby_have_no_license_for_it
    marks = { "GCC: (" => "GCC's runtime library", "libunwind: " => "LLVM's libunwind", "Mingw-w64 runtime failure" => "MinGW-w64's runtime" }
    marks.each do |mark, name|
      with_app(extension: EXTENSION.sub("GCC: (", mark), headings: "") { |app| assert_lacks app, name }
    end
  end

  def test_reads_the_folders_of_cargo_as_windows_writes_them
    with_app(notices: "", extension: EXTENSION.tr("/", "\\")) do |app|
      assert_lacks app, "added 1.0.0; git-gem 0.1.0; regex-syntax 0.8.12; Rust's standard library, commit #{COMMIT}"
    end
  end

  def test_refuses_an_app_that_shows_no_library
    with_app(extension: "") do |app|
      failure = assert_raises(AppCheck::Failure) { AppNotices.new(app).check }

      assert_match(/\Ano Rust library left its name/, failure.message)
    end
  end

  private def assert_lacks(app, works)
    failure = assert_raises(AppCheck::Failure) { AppNotices.new(app).check }

    assert_equal "it lacks the notices of #{works}. For a gem or a Rust library, run bundle exec rake notices:write, and commit what it writes.", failure.message
  end

  private def with_app(ruby: "lib", notices: NOTICES, extension: EXTENSION, headings: "=== licenses/GCC-exception-3.1.txt\n")
    gems = "#{ruby}/ruby/gems/4.1.0"
    sbom = { "packages" => [{ "name" => "brought (bundled gem)", "versionInfo" => "2.0.0" }] }
    files = {
      "app/Gemfile.lock" => LOCK,
      "app/notices/LICENSE-DEPENDENCIES.txt" => notices,
      "app/notices/LICENSE-RUST.html" => "",
      "notices/NOTICES.txt" => "",
      "notices/outfit/NOTICES.txt" => headings,
      "notices/outfit/sbom.spdx.json" => JSON.generate(sbom),
      "#{gems}/specifications/brought-2.0.0.gemspec" => "",
      "#{gems}/specifications/added-1.0.0-x86_64-linux.gemspec" => "",
      "#{gems}/bundler/gems/x-abc/lib/x.so" => extension,
    }
    Dir.mktmpdir do |app|
      files.each do |path, text|
        FileUtils.mkdir_p(File.dirname(File.join(app, path)))
        File.binwrite(File.join(app, path), text)
      end
      yield app
    end
  end
end
