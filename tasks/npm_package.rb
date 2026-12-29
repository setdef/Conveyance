# frozen_string_literal: true

require "fileutils"
require "open3"
require_relative "ctrl_c"
require_relative "environment"
require_relative "npm_registry"
require_relative "windows_app"

# A package for npm that holds the app for one platform, installed as a person
# installs Conveyance: by the name of the main package, in a project, with a
# registry on this computer that has each .tgz file beside the package's. npm
# chooses the package of the computer. This is one for macOS or Linux.
class NpmPackage
  def self.at(path) = (path.include?("-win32-") ? Windows : self).new(path)

  NAME = "@setdef/conveyance"

  # Where npm's trusted publishing says that a package is from.
  REPOSITORY = "https://github.com/setdef/Conveyance"

  # Each platform that a release has, as Node and as Ruby name it.
  PLATFORMS = {
    "darwin-arm64" => "arm64-darwin",
    "linux-x64" => "x86_64-linux",
    "linux-x64-musl" => "x86_64-linux-musl",
    "win32-x64" => "x64-mingw-ucrt",
  }.freeze

  attr_reader :path

  # +tools+ is the folder of the `node`, `npm`, and `npx` of the person who
  # installs the app.
  def initialize(path, tools: nil, inherited: ENV)
    @path = path
    @tools = tools
    @inherited = inherited
  end

  def platform = PLATFORMS.fetch(node_platform)

  # The status of a command that can't start its app because the app isn't
  # there. A check of doc comments exits with 0, 1, or 2.
  NOT_THERE = 127

  # Raises AppCheck::Failure unless npm installs this computer's package and no
  # other, `npx` runs it too, and somebody whose computer has no package, or who
  # left out optional dependencies, is told.
  def install(folder)
    registry = NpmRegistry.new(Dir[File.join(File.dirname(path), "*.tgz")])
    publishable(registry.manifests.values)
    project = make(folder, "project", "package.json" => "{}\n")
    registry.serve(node: tool("node"), folder:) do |url|
      npm(folder, url, project, "npm", "install", "--save-dev", NAME)
      installs_one_package(project)
      runs_without_an_install(folder, url)
      says_there_is_no_build(folder)
      says_its_package_is_not_installed(folder, url)
    end
  end

  def app(folder) = File.join(folder, "project", "node_modules", "@setdef", "conveyance-#{node_platform}", "app")

  def ruby(folder) = File.join(app(folder), "bin", "ruby")

  def command(folder, project = "project") = [File.join(folder, project, "node_modules", ".bin", "conveyance")]

  # npm's command is a script for Node.
  def environment(folder) = Environment.cleared(home: folder, path: [tools], inherited: @inherited)

  def ctrl_c(folder, **) = CtrlC.new(command(folder), **)

  def interrupted = "SIGINT"

  def words = AppCheck::WORDS

  private def node_platform = File.basename(path, ".tgz")[/\Asetdef-conveyance-(.+)-\d/, 1]

  private def tools = @tools ||= File.dirname(Environment.program("node", path: @inherited.fetch("PATH")))

  private def tool(name) = Environment.program(name, path: tools, extensions: [".cmd", ".exe", ""])

  private def make(folder, name, files = {})
    File.join(folder, name).tap do |made|
      FileUtils.mkdir_p(made)
      files.each { |file, text| File.write(File.join(made, file), text) }
    end
  end

  # What Cutter needs to publish the packages as they are.
  private def publishable(manifests)
    manifests.each do |manifest|
      url = manifest.dig("repository", "url")
      fail!("#{manifest['name']}: its repository is #{url.inspect}, not #{REPOSITORY}") unless url == REPOSITORY
    end
    main = manifests.find { |manifest| manifest["name"] == NAME } || fail!("no #{NAME} beside #{path}")
    wanted = PLATFORMS.keys.to_h { |platform| ["#{NAME}-#{platform}", main.fetch("version")] }
    listed = main["optionalDependencies"]
    fail!("#{NAME} lists #{listed.inspect}, not #{wanted.inspect}") unless listed == wanted
  end

  private def installs_one_package(project)
    installed = Dir.children(File.join(project, "node_modules", "@setdef")).sort
    wanted = ["conveyance", "conveyance-#{node_platform}"]
    fail!("npm installed #{installed.join(', ')}, not #{wanted.join(' and ')}") unless installed == wanted
  end

  private def runs_without_an_install(folder, url)
    once = make(folder, "once")
    version = npm(folder, url, once, "npx", "--yes", NAME, "--version")
    fail!("npx #{NAME} --version printed #{version.inspect}") unless version.start_with?("conveyance ")
  end

  private def says_there_is_no_build(folder)
    other = File.join(__dir__, "npm_other_arch.cjs")
    environment = environment(folder).merge("NODE_OPTIONS" => "--require \"#{other}\"")
    message = /\Aconveyance: there is no build for \w+-riscv64(-musl)?\.\n\z/
    cannot_start("on a processor without a package", command(folder), environment, message)
  end

  private def says_its_package_is_not_installed(folder, url)
    project = make(folder, "bare", "package.json" => "{}\n")
    npm(folder, url, project, "npm", "install", "--save-dev", "--omit=optional", NAME)
    message = "conveyance: the package #{NAME}-#{node_platform} isn't installed. Install again, with optional dependencies.\n"
    cannot_start("without its platform's package", command(folder, "bare"), environment(folder), message)
  end

  # Raises unless +command+ says +message+, a String or a Regexp, and nothing
  # else, and exits with NOT_THERE.
  private def cannot_start(where, command, environment, message)
    out, err, status = Open3.capture3(environment, *command, unsetenv_others: true)
    return if out.empty? && message === err && status.exitstatus == NOT_THERE

    fail!("#{where}, expected a message that says so and status #{NOT_THERE}, and got #{[out, err, status.exitstatus].inspect}")
  end

  # Runs npm or npx against the registry at +url+, and returns what it printed.
  private def npm(folder, url, project, name, *words)
    settings = {
      "npm_config_registry" => url,
      "npm_config_cache" => File.join(folder, "cache-#{File.basename(project)}"),
      "npm_config_userconfig" => File.join(folder, "npmrc"),
      "npm_config_audit" => "false",
      "npm_config_fund" => "false",
      "npm_config_update_notifier" => "false",
    }
    # npm and npx start a shell, which the command of the app never does.
    shells = Environment.cleared(home: folder, path: [tools, "/usr/bin", "/bin"], inherited: @inherited)
    out, err, status = Open3.capture3(shells.merge(settings), tool(name), *words, chdir: project, unsetenv_others: true)
    fail!("#{name} #{words.join(' ')} failed:\n#{out}#{err}") unless status.success?
    out
  end

  private def fail!(message) = raise(AppCheck::Failure, message)

  # One for Windows, where npm's command is a batch file.
  class Windows < self
    include WindowsApp

    def ruby(folder) = File.join(app(folder), "ruby", "bin", "ruby.exe")

    # cmd.exe takes a / in a command's path for the start of a switch.
    def command(folder, project = "project") = ["#{super.first}.cmd".tr("/", "\\")]
  end
end
