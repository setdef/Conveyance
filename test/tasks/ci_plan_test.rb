# frozen_string_literal: true

require "open3"
require "tmpdir"
require_relative "../test_helper"
require_relative "../../tasks/ci_plan"

class CiPlanTest < Minitest::Test
  # A commit's files, without a repository. +changed+ is what differs from the
  # commit that it is compared with, and +tags+ are the repository's.
  FakeCommit = Struct.new(:files, :changed, :tags) do
    def read(path) = files[path]

    def tag?(name) = tags.include?(name)

    def changed_since(_other) = changed.to_a
  end

  LOCK = <<~LOCK
    GIT
      remote: https://github.com/setdef/Ferro
      revision: aaaa
      specs:
        ferro-usage_lib (0.12.0)

    PATH
      remote: .
      specs:
        conveyance (0.1.0)
          ferro-usage_lib (~> 0.12)
          rbs (~> 4.4)

    GEM
      remote: https://rubygems.org/
      specs:
        rake (13.4.2)
        rbs (4.4.0)
          prism (>= 1.6.0)
        prism (2.3.0)

    PLATFORMS
      ruby

    DEPENDENCIES
      conveyance!
      rake

    BUNDLED WITH
      4.1.4
  LOCK

  PINS = <<~TOML
    "github:outfit-rb/builds" = { version = "1.1.0" }
    rust = "1.100.1"
    "github:setdef/Fledge" = { version = "0.34.0" }
    python = "3.15"
  TOML

  PROJECT = {
    "mise.toml" => PINS,
    "fledge.kdl" => "name \"Conveyance\"\n",
    "Gemfile.lock" => LOCK,
    "lib/conveyance/version.rb" => "module Conveyance\n  VERSION = \"0.1.0\"\nend\n",
    "lib/shop.rb" => "class Shop\n  def total = 0\nend\n",
    "lib/door.rb" => "trap('INT') { }\n",
    "test/shop_test.rb" => "assert true\n",
    "test/door_test.rb" => "assert true\n",
  }.freeze

  def test_takes_no_mac_for_documentation_or_for_code_that_is_the_same_everywhere
    assert_empty reasons({})
    assert_empty reasons("README.md" => "# Shop\n", "docs/design.md" => "Why.\n")
    assert_empty reasons("lib/shop.rb" => "class Shop\n  def total = 1\nend\n", "test/shop_test.rb" => "assert false\n")
    assert_empty reasons("lib/shop.rb" => nil)
  end

  def test_takes_a_mac_for_code_that_depends_on_the_system_and_says_which
    assert_equal ["lib/shop.rb has Dir.glob (a folder lists its files in the system's order)"],
      reasons("lib/shop.rb" => "Dir.glob('*')\n")
  end

  def test_takes_a_mac_when_a_file_stops_depending_on_the_system
    assert_match(%r{\Alib/door\.rb has trap}, reasons("lib/door.rb" => "nil\n").first)
    assert_match(%r{\Alib/door\.rb has trap}, reasons("lib/door.rb" => nil).first)
  end

  def test_takes_a_mac_for_the_test_of_a_file_that_depends_on_the_system
    assert_match(%r{\Alib/door\.rb has trap}, reasons("test/door_test.rb" => "assert false\n").first)
  end

  def test_takes_a_mac_for_a_file_that_it_cant_read_as_ruby
    assert_equal ["lib/shop.rb isn't Ruby that Prism can read"], reasons("lib/shop.rb" => "def (\n")
  end

  def test_takes_a_mac_when_the_apps_gems_ruby_or_fledge_change
    [
      ["Gemfile.lock", "rbs (4.4.0)", "rbs (4.5.0)"],
      ["Gemfile.lock", "prism (2.3.0)", "prism (2.4.0)"],
      ["Gemfile.lock", "aaaa", "bbbb"],
      ["mise.toml", "1.1.0", "1.2.0"],
      ["mise.toml", "0.34.0", "0.35.0"],
      ["mise.toml", "1.100.1", "1.101.0"],
      ["fledge.kdl", "Conveyance", "Other"],
    ].each do |file, old, new|
      assert_equal ["the app's gems, Ruby, or Fledge changed"], reasons(file => PROJECT[file].sub(old, new)), new
    end
  end

  def test_takes_no_mac_for_another_gem_tool_or_version_of_conveyance
    assert_empty reasons("Gemfile.lock" => LOCK.sub("rake (13.4.2)", "rake (13.5.0)").gsub("0.1.0", "0.2.0"), "mise.toml" => PINS.sub("3.15", "3.16"))
  end

  def test_takes_a_mac_for_a_change_to_the_workflow_that_has_its_job
    assert_equal ["the CI workflow changed"], reasons(".github/workflows/ci.yml" => "on: push\n")
  end

  def test_takes_a_mac_until_the_version_in_the_files_has_its_tag
    assert_equal ["v0.1.0 isn't out yet"], reasons({}, tags: ["v0.0.9"])
    assert_empty reasons({}, tags: ["v0.0.9", "v0.1.0"])
  end

  def test_takes_a_mac_for_a_run_that_no_push_started
    assert_equal ["no push started the run, so its jobs do all of their work"], reasons({}, pushed: false)
  end

  def test_takes_a_mac_when_no_run_has_passed_to_compare_with
    plan = CiPlan::Mac.new(head: FakeCommit.new(PROJECT, [], ["v0.1.0"]), base: nil, pushed: true)

    assert_equal ["no run has passed to compare this commit with"], plan.reasons
  end

  def test_the_build_cops_search_takes_a_mac_only_after_a_failure_on_one
    assert_equal ["the job that failed ran on a Mac"], reasons({}, tags: [], failed_jobs: %w[gate macos])
    assert_empty reasons({ "lib/door.rb" => "nil\n" }, tags: [], pushed: false, failed_jobs: ["linux / app"])
  end

  def test_takes_windows_for_what_takes_a_mac_but_the_apps_gems
    assert_empty windows({})
    assert_empty windows("Gemfile.lock" => LOCK.sub("rbs (4.4.0)", "rbs (4.5.0)"), "fledge.kdl" => "name \"Other\"\n")
    assert_equal ["v0.1.0 isn't out yet"], windows({}, tags: [])
    assert_equal ["the CI workflow changed"], windows(".github/workflows/ci.yml" => "on: push\n")
    assert_match(%r{\Alib/door\.rb has trap}, windows("lib/door.rb" => "nil\n").first)
  end

  def test_takes_windows_when_the_tools_that_only_it_uses_change
    assert_equal ["mise.windows.toml changed"], windows("mise.windows.toml" => "[tools]\n")
    assert_empty reasons("mise.windows.toml" => "[tools]\n")
  end

  def test_the_build_cops_search_takes_windows_only_after_a_failure_there
    assert_equal ["the job that failed ran on a Windows computer"], windows({}, failed_jobs: %w[windows])
    assert_empty windows({ "lib/door.rb" => "nil\n" }, failed_jobs: ["macos", "apps-on-linux"])
  end

  def test_writes_what_the_workflow_reads_and_says_why
    in_repository do |root, base|
      commit(root, "lib/shop.rb" => "Signal.list\n")

      out, err = program(root, base)
      assert_match(/\Amac=true\ngems_key=\h{64}\nbundle_key=\h{64}\nwindows=true\n\z/, out)
      why = "lib/shop.rb has Signal (signals and processes are each system's own)"
      assert_equal "macOS: #{why}\nWindows: #{why}\n", err
      assert_equal "macOS: nothing here can differ there\nWindows: nothing here can differ there\n", program(root, "HEAD").last
    end
  end

  def test_takes_a_mac_when_the_program_cant_find_the_commit_to_compare_with
    in_repository do |root, _base|
      assert_match(/\Amac=true\n/, program(root, "").first)
      assert_match(/\Amac=true\n/, program(root, "0" * 40).first)
      assert_match(/\Amac=false\n/, program(root, "", "FAILED_JOBS" => "gate").first)
    end
  end

  def test_takes_a_mac_when_the_program_finds_no_tag_for_the_version_in_the_files
    in_repository do |root, base|
      git(root, "tag", "--delete", "v0.1.0")

      assert_equal "macOS: v0.1.0 isn't out yet\nWindows: v0.1.0 isn't out yet\n", program(root, base).last
    end
  end

  def test_takes_a_mac_when_the_program_runs_for_another_event_than_a_push
    in_repository do |root, base|
      assert_match(/\Amac=false\n/, program(root, base).first)
      assert_match(/\Amac=true\n.*^windows=true\n\z/m, program(root, base, "GITHUB_EVENT_NAME" => "workflow_dispatch").first)
    end
  end

  # Why a commit that writes +files+ over PROJECT takes a Mac. A file that it
  # writes as nil, it deletes.
  private def reasons(files, options = {}) = plan(CiPlan::Mac, files, options).reasons

  # Why the same commit takes a Windows computer.
  private def windows(files, options = {}) = plan(CiPlan::Windows, files, options).reasons

  private def plan(kind, files, options)
    tags = options.delete(:tags) || ["v0.1.0"]
    head = PROJECT.merge(files).compact
    kind.new(head: FakeCommit.new(head, files.keys, tags), base: FakeCommit.new(PROJECT), pushed: true, **options)
  end

  private def in_repository
    Dir.mktmpdir do |root|
      git(root, "init", "--quiet")
      commit(root, PROJECT)
      git(root, "tag", "v0.1.0")
      yield root, git(root, "rev-parse", "HEAD").chomp
    end
  end

  private def commit(root, files)
    files.each do |path, text|
      file = File.join(root, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.binwrite(file, text)
    end
    git(root, "add", "--all")
    git(root, "commit", "--quiet", "--message=change")
  end

  private def git(root, *words)
    settings = ["-c", "user.name=a", "-c", "user.email=a@example.invalid", "-c", "commit.gpgsign=false"]
    out, err, status = Open3.capture3(clean, "git", *settings, *words, chdir: root)
    assert_predicate status, :success?, err
    out
  end

  private def program(root, base, variables = {})
    environment = clean.merge("BASE" => base, "FAILED_JOBS" => nil, "GITHUB_EVENT_NAME" => "push", **variables)
    out, err, status = Open3.capture3(environment, RbConfig.ruby, File.expand_path("../../tasks/ci_plan.rb", __dir__), chdir: root)
    assert_predicate status, :success?, err
    [out, err]
  end

  # A commit hook's git variables would point a command back at this project.
  private def clean = ENV.keys.grep(/\AGIT_/).to_h { [it, nil] }
end
