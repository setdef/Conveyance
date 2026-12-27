# frozen_string_literal: true

require_relative "ctrl_c"
require_relative "environment"
require_relative "windows_app"

# A gem that holds the app for one platform, installed with `gem install` from
# its file into a folder of its own. This is one for macOS or Linux.
class GemFile
  def self.at(path) = (path.include?("-mingw-") ? Windows : self).new(path)

  attr_reader :path

  # +gem+ is the `gem` command of the person who installs the app.
  def initialize(path, gem: nil, inherited: ENV)
    @path = path
    @gem = gem
    @inherited = inherited
  end

  # The name is conveyance-VERSION-PLATFORM, and RubyGems writes -gnu after a
  # platform with glibc.
  def platform = File.basename(path, ".gem").split("-", 3).last.delete_suffix("-gnu")

  # RubyGems gets no folder with a compiler on PATH, only that of its own Ruby.
  def install(folder)
    command = [gem_command, "install", "--document", "--no-user-install", path]
    system(environment(folder), *command, unsetenv_others: true, exception: true)
  end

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

  private def gem_command = @gem ||= Environment.program("gem", path: @inherited.fetch("PATH"), extensions:)

  private def extensions = [""]

  private def gem_home(folder) = File.join(folder, "gems")

  private def app(folder) = Dir[File.join(gem_home(folder), "gems", "conveyance-*", "libexec")].fetch(0)

  # One for Windows, where the command is a batch file.
  class Windows < self
    include WindowsApp

    def ruby(folder) = File.join(app(folder), "ruby", "bin", "ruby.exe")

    # cmd.exe takes a / in a command's path for the start of a switch.
    def command(folder) = ["#{super.first}.bat".tr("/", "\\")]

    private def extensions = [".cmd", ".bat", ".exe"]
  end
end
