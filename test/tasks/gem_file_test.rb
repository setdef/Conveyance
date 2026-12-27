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

  # `gem install` of this computer's Ruby, with a gem that is built here.
  def test_installs_a_gem_from_its_file_into_a_folder_of_its_own
    Dir.mktmpdir do |folder|
      gem = AppFile.at(build(folder))
      gem.install(folder)

      assert_path_exists gem.command(folder).first.tr("\\", "/")
      assert_match(%r{/gems/conveyance-1\.2\.3[^/]*/libexec/.*ruby(\.exe)?\z}, gem.ruby(folder))
    end
  end

  private def build(folder)
    specification = Gem::Specification.new do |spec|
      spec.name = "conveyance"
      spec.version = "1.2.3"
      spec.platform = Gem::Platform.local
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
      Gem::DefaultUserInteraction.use_ui(Gem::SilentUI.new) { File.expand_path(Gem::Package.build(specification, true)) }
    end
  end
end
