# frozen_string_literal: true

require "rubygems/package"
require_relative "ctrl_c"
require_relative "environment"
require_relative "windows_app"

# A gem that holds the app for one platform, installed with `gem install` from
# its file into a folder of its own. This is one for macOS or Linux.
class GemFile
  def self.at(path) = (path.include?("-mingw-") ? Windows : self).new(path)

  # Each platform that the gems of a release have, as RubyGems has it for that
  # computer.
  PLATFORMS = %w[arm64-darwin x64-mingw-ucrt x86_64-linux-gnu x86_64-linux-musl].freeze

  # The last RubyGems that takes a gem for musl on a system with glibc too,
  # where its command can't run. The gem for musl has to refuse it.
  TAKES_MUSL_ON_GLIBC = Gem::Version.new("3.3.20")

  attr_reader :path

  # +gem+ is the `gem` command of the person who installs the app, +platforms+
  # those that the gem may have, and +shell+ runs the command.
  def initialize(path, gem: nil, inherited: ENV, platforms: PLATFORMS, shell: Kernel)
    @path = path
    @gem = gem
    @inherited = inherited
    @platforms = platforms
    @shell = shell
  end

  # The name is conveyance-VERSION-PLATFORM, and RubyGems writes -gnu after a
  # platform with glibc.
  def platform = File.basename(path, ".gem").split("-", 3).last.delete_suffix("-gnu")

  # Raises AppCheck::Failure for a gem that a release can't have. It installs
  # from the folder that has the file, where RubyGems also looks for the gem
  # by its platform. RubyGems gets no folder with a compiler on PATH, only that
  # of its own Ruby.
  def install(folder)
    publishable
    command = [gem_command, "install", "--document", "--no-user-install", File.basename(path)]
    @shell.system(environment(folder), *command, chdir: File.dirname(path), unsetenv_others: true, exception: true)
  end

  def app(folder) = Dir[File.join(gem_home(folder), "gems", "conveyance-*", "libexec")].fetch(0)

  def ruby(folder) = File.join(app(folder), "bin", "ruby")

  def command(folder) = [File.join(gem_home(folder), "bin", "conveyance")]

  def environment(folder)
    cleared = Environment.cleared(home: folder, path: [File.dirname(gem_command)], inherited: @inherited)
    cleared.merge("GEM_HOME" => gem_home(folder))
  end

  def ctrl_c(folder, **) = CtrlC.new(command(folder), **)

  # How Ctrl-C ends the app: on macOS and Linux, the signal itself does.
  def interrupted = "SIGINT"

  def words = AppCheck::WORDS

  private def publishable
    specification = Gem::Package.new(path).spec
    # RubyGems.org takes a gem's platform, and the name of its file there, from
    # the platform as the gem has it written.
    written = specification.original_platform.to_s
    unless @platforms.include?(written) && path.end_with?("-#{written}.gem")
      fail!("its platform is #{written.inspect}, and a release's gems have one of #{@platforms.join(', ')}, in the file's name too")
    end
    return unless written.end_with?("-musl") && specification.required_rubygems_version.satisfied_by?(TAKES_MUSL_ON_GLIBC)

    fail!("it lets RubyGems #{TAKES_MUSL_ON_GLIBC} install it, which does so on glibc too; a gem for musl requires 3.3.21 or later")
  end

  private def fail!(message) = raise(AppCheck::Failure, message)

  private def gem_command = @gem ||= Environment.program("gem", path: @inherited.fetch("PATH"), extensions:)

  private def extensions = [""]

  private def gem_home(folder) = File.join(folder, "gems")

  # One for Windows, where the command is a batch file.
  class Windows < self
    include WindowsApp

    def ruby(folder) = File.join(app(folder), "ruby", "bin", "ruby.exe")

    # cmd.exe takes a / in a command's path for the start of a switch.
    def command(folder) = ["#{super.first}.bat".tr("/", "\\")]

    private def extensions = [".cmd", ".bat", ".exe"]
  end
end
