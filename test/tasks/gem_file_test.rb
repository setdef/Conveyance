# frozen_string_literal: true

require_relative "../test_helper"
require "rubygems/package"
require "tmpdir"
require_relative "../../tasks/app_file"

class GemFileTest < Minitest::Test
  LINUX = "tmp/dist/conveyance-1.2.3-x86_64-linux-gnu.gem"
  MUSL = "tmp/dist/conveyance-1.2.3-x86_64-linux-musl.gem"
  WINDOWS = "tmp/dist/conveyance-1.2.3-x64-mingw-ucrt.gem"

  def test_the_platform_of_a_gem_is_in_its_name
    platforms = [LINUX, MUSL, WINDOWS].map { |path| AppFile.at(path).platform }

    assert_equal %w[x86_64-linux x86_64-linux-musl x64-mingw-ucrt], platforms
  end

  def test_a_gem_is_installed_and_started_with_nothing_of_the_computers
    gem = GemFile.new(LINUX, gem: "/opt/ruby/bin/gem", inherited: { "PATH" => "/usr/bin" })

    assert_equal ["out/gems/bin/conveyance"], gem.command("out")
    assert_equal({ "PATH" => "/opt/ruby/bin", "HOME" => "out", "USERPROFILE" => "out", "GEM_HOME" => "out/gems" }, gem.environment("out"))
    assert_equal ["SIGINT", AppCheck::WORDS], [gem.interrupted, gem.words]
    assert_instance_of CtrlC, gem.ctrl_c("out")
  end

  def test_a_gem_for_windows_has_a_batch_file_for_its_command
    gem = AppFile.at(WINDOWS)

    assert_equal ["out\\gems\\bin\\conveyance.bat"], gem.command("out")
    assert_equal 130, gem.interrupted
    refute_includes gem.words, "a&b"
    assert_equal File.expand_path("../../tasks/press_ctrl_c.rb", __dir__), gem.ctrl_c("out").command[1]
  end

  # RubyGems looks for a gem in the folder that has its file, so a person who
  # runs `gem install` there gets what only that folder shows.
  def test_installs_a_gem_from_the_folder_that_has_its_file
    Dir.mktmpdir do |folder|
      path = build(folder, platform: "x86_64-linux-gnu")
      shell = Shell.new
      GemFile.new(path, gem: "/opt/ruby/bin/gem", inherited: { "PATH" => "" }, shell:).install(folder)

      assert_equal [[["/opt/ruby/bin/gem", "install", "--document", "--no-user-install", File.basename(path)], File.dirname(path)]], shell.calls
    end
  end

  # RubyGems reads arm64-darwin-gnu as arm64-darwin, and RubyGems.org keeps it
  # as written.
  def test_refuses_a_gem_whose_platform_is_not_one_of_a_releases
    Dir.mktmpdir do |folder|
      path = build(folder, platform: "arm64-darwin-gnu", file: "conveyance-1.2.3-arm64-darwin.gem")
      shell = Shell.new
      failure = assert_raises(AppCheck::Failure) { GemFile.new(path, shell:).install(folder) }

      assert_match(/"arm64-darwin-gnu"/, failure.message)
      assert_empty shell.calls
    end
  end

  def test_refuses_a_gem_whose_file_is_not_named_for_its_platform
    Dir.mktmpdir do |folder|
      path = build(folder, platform: "x86_64-linux-musl", file: "conveyance-1.2.3-x86_64-linux.gem")

      assert_raises(AppCheck::Failure) { GemFile.new(path, shell: Shell.new).install(folder) }
    end
  end

  # RubyGems before 3.3.21 takes a gem for musl on a system with glibc too,
  # where its command can't run.
  def test_refuses_a_gem_for_musl_that_an_older_rubygems_would_install_for_glibc
    Dir.mktmpdir do |folder|
      path = build(folder, platform: "x86_64-linux-musl")
      shell = Shell.new
      failure = assert_raises(AppCheck::Failure) { GemFile.new(path, shell:).install(folder) }

      assert_match(/3\.3\.21/, failure.message)
      assert_empty shell.calls
    end
  end

  def test_installs_a_gem_for_musl_that_requires_a_rubygems_that_knows_musl
    Dir.mktmpdir do |folder|
      path = build(folder, platform: "x86_64-linux-musl", rubygems: ">= 3.3.21")
      shell = Shell.new
      GemFile.new(path, gem: "/opt/ruby/bin/gem", inherited: { "PATH" => "" }, shell:).install(folder)

      assert_equal 1, shell.calls.size
    end
  end

  # `gem install` of this computer's Ruby, with a gem that is built here.
  def test_installs_a_gem_from_its_file_into_a_folder_of_its_own
    Dir.mktmpdir do |folder|
      path = build(folder, platform: Gem::Platform.local.to_s)
      gem = path.include?("-mingw-") ? GemFile::Windows : GemFile
      gem = gem.new(path, platforms: [Gem::Platform.local.to_s])
      gem.install(folder)

      assert_path_exists gem.command(folder).first.tr("\\", "/")
      assert_match(%r{/gems/conveyance-1\.2\.3[^/]*/libexec/.*ruby(\.exe)?\z}, gem.ruby(folder))
    end
  end

  # What GemFile runs `gem install` with, which keeps the words and the folder.
  class Shell
    attr_reader :calls

    def initialize
      @calls = []
    end

    def system(_environment, *command, chdir:, **)
      @calls << [command, chdir]
    end
  end

  # The path of a gem of +platform+, built in +folder+, and named +file+.
  private def build(folder, platform:, file: nil, rubygems: ">= 0")
    specification = Gem::Specification.new do |spec|
      spec.name = "conveyance"
      spec.version = "1.2.3"
      spec.platform = platform
      spec.required_rubygems_version = rubygems
      spec.summary = "A gem for a test"
      spec.authors = ["setdef"]
      spec.bindir = "exe"
      spec.executables = ["conveyance"]
      spec.files = ["exe/conveyance", "libexec/conveyance"]
    end
    Dir.chdir(folder) do
      %w[exe libexec].each { |name| Dir.mkdir(name) }
      File.write("exe/conveyance", "#!/usr/bin/env ruby\n")
      File.write("libexec/conveyance", "")
      built = Gem::DefaultUserInteraction.use_ui(Gem::SilentUI.new) { Gem::Package.build(specification, true) }
      File.rename(built, file) if file
      File.expand_path(file || built)
    end
  end
end
