# frozen_string_literal: true

require_relative "../test_helper"
require "json"
require "rubygems/package"
require "tmpdir"
require "zlib"
require_relative "../../tasks/app_file"

class NpmPackageTest < Minitest::Test
  LINUX = "tmp/dist/setdef-conveyance-linux-x64-1.2.3.tgz"
  MUSL = "tmp/dist/setdef-conveyance-linux-x64-musl-1.2.3.tgz"
  WINDOWS = "tmp/dist/setdef-conveyance-win32-x64-1.2.3.tgz"

  # The command of a main package, which says what the one that Fledge writes
  # says on a processor without a package, and where npm left the computer's
  # package out.
  COMMAND = <<~JS
    #!/usr/bin/env node
    function fail(reason) {
      console.error(`conveyance: ${reason}`);
      process.exit(127);
    }
    if (process.arch === "riscv64") fail(`there is no build for ${process.platform}-${process.arch}.`);
    const name = "@setdef/conveyance-linux-x64";
    try {
      require.resolve(`${name}/package.json`);
    } catch {
      fail(`the package ${name} isn't installed. Install again, with optional dependencies.`);
    }
    console.log("conveyance 1.2.3");
  JS

  def test_the_platform_of_a_package_is_in_its_name
    platforms = [LINUX, MUSL, WINDOWS].map { |path| AppFile.at(path).platform }

    assert_equal %w[x86_64-linux x86_64-linux-musl x64-mingw-ucrt], platforms
  end

  def test_a_packages_command_runs_on_node_alone
    package = NpmPackage.new(LINUX, tools: "/opt/node/bin", inherited: {})

    assert_equal ["out/project/node_modules/.bin/conveyance"], package.command("out")
    assert_equal "out/project/node_modules/@setdef/conveyance-linux-x64/app/bin/ruby", package.ruby("out")
    assert_equal "/opt/node/bin", package.environment("out")["PATH"]
    assert_equal ["SIGINT", AppCheck::WORDS], [package.interrupted, package.words]
    assert_instance_of CtrlC, package.ctrl_c("out")
  end

  def test_a_package_for_windows_has_a_batch_file_for_its_command
    package = AppFile.at(WINDOWS)

    assert_equal ["out\\project\\node_modules\\.bin\\conveyance.cmd"], package.command("out")
    assert_equal "out/project/node_modules/@setdef/conveyance-win32-x64/app/ruby/bin/ruby.exe", package.ruby("out")
    assert_equal 130, package.interrupted
  end

  def test_installs_this_computers_package_from_a_registry_of_its_own
    with_packages do |folder, path|
      package = here(path)
      package.install(folder)

      answer = AppCheck::Run.new(package.command(folder), environment: package.environment(folder), unsetenv_others: true).call(folder)

      assert_equal ["conveyance 1.2.3\n", "", 0], answer
    end
  end

  def test_fails_packages_that_cutter_cannot_publish
    assert_fails(/its repository is nil/, repository: nil)
    assert_fails(/lists/, listed: NpmPackage::PLATFORMS.keys.drop(1))
  end

  def test_fails_a_command_that_says_nothing_of_a_processor_without_a_package
    assert_fails(/without a package/, command: "#!/usr/bin/env node\nconsole.log('conveyance 1.2.3');\n")
  end

  # 1 is the status of a check that finds comments to move, and 2 that of one
  # that finds a problem.
  def test_fails_a_command_that_exits_as_a_check_does_on_a_processor_without_a_package
    [1, 2].each do |status|
      assert_fails(/without a package/, command: COMMAND.sub("process.exit(127)", "process.exit(#{status})"))
    end
  end

  def test_fails_a_command_that_says_nothing_of_the_package_that_npm_left_out
    silent = COMMAND.sub("fail(`the package ${name} isn't installed. Install again, with optional dependencies.`)", "process.exit(1)")

    assert_fails(/without its platform's package/, command: silent)
  end

  private def assert_fails(message, **)
    with_packages(**) do |folder, path|
      assert_match message, assert_raises(AppCheck::Failure) { here(path).install(folder) }.message
    end
  end

  # The package at +path+, installed as this computer installs one.
  private def here(path) = (Gem.win_platform? ? NpmPackage::Windows : NpmPackage).new(path)

  # Packages as Fledge writes them, but that the one for linux-x64 is for this
  # computer, whatever it is, and no other is.
  private def with_packages(repository: NpmPackage::REPOSITORY, listed: NpmPackage::PLATFORMS.keys, command: COMMAND)
    Dir.mktmpdir do |folder|
      common = { "version" => "1.2.3", "repository" => repository && { "type" => "git", "url" => repository } }.compact
      optional = listed.to_h { |platform| ["#{NpmPackage::NAME}-#{platform}", "1.2.3"] }
      main = { "name" => NpmPackage::NAME, "bin" => { "conveyance" => "bin/conveyance.js" }, "optionalDependencies" => optional }
      pack(File.join(folder, "setdef-conveyance-1.2.3.tgz"), common.merge(main), "bin/conveyance.js" => command)
      NpmPackage::PLATFORMS.each_key do |platform|
        manifest = common.merge("name" => "#{NpmPackage::NAME}-#{platform}", "os" => [(platform == "linux-x64") ? this_os : "aix"])
        pack(File.join(folder, "setdef-conveyance-#{platform}-1.2.3.tgz"), manifest)
      end
      yield folder, File.join(folder, "setdef-conveyance-linux-x64-1.2.3.tgz")
    end
  end

  # This computer's system, as Node names it.
  private def this_os
    return "win32" if Gem.win_platform?

    RUBY_PLATFORM.include?("darwin") ? "darwin" : "linux"
  end

  private def pack(path, manifest, files = {})
    File.open(path, "wb") do |stream|
      Zlib::GzipWriter.wrap(stream) do |gzip|
        Gem::Package::TarWriter.new(gzip) do |tar|
          files.merge("package.json" => JSON.generate(manifest)).each do |name, text|
            tar.add_file_simple("package/#{name}", 0o755, text.bytesize) { |entry| entry.write(text) }
          end
        end
      end
    end
  end
end
