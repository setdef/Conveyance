# frozen_string_literal: true

require_relative "app_check"
require_relative "ctrl_c"
require_relative "environment"
require_relative "windows_app"

# An app's archive, as `fledge build` writes it: one folder named like the
# archive, with the app for one platform. This is one for macOS or Linux.
class Archive
  def self.at(path) = (path.end_with?(".zip") ? Windows : self).new(path)

  attr_reader :path

  def initialize(path)
    @path = path
  end

  def platform = name.delete_prefix("Conveyance-")

  def install(folder) = system(*unpack(folder), exception: true)

  # The command that unpacks the archive into +folder+.
  def unpack(folder) = [tar, "-xf", path, "-C", folder]

  # The app's folder in +folder+, once it is unpacked there.
  def app(folder) = File.join(folder, name)

  # The Ruby that the app unpacked into +folder+ runs on.
  def ruby(folder) = File.join(app(folder), "bin", "ruby")

  def program(folder) = File.join(app(folder), "conveyance")

  def command(folder) = [program(folder)]

  # Nothing on PATH, since the archive has all that the app needs.
  def environment(folder) = { "PATH" => File.join(folder, "empty") }

  # What presses Ctrl-C while the app unpacked into +folder+ prints. +options+
  # are Process.spawn's.
  def ctrl_c(folder, **) = CtrlC.new(command(folder), **)

  # How Ctrl-C ends the app: on macOS and Linux, the signal itself does.
  def interrupted = "SIGINT"

  def words = AppCheck::WORDS

  private def name = File.basename(path, ".tar.gz")

  private def tar = "tar"

  # One for Windows.
  class Windows < self
    include WindowsApp

    def initialize(path, system_root: ENV.fetch("SystemRoot", nil))
      super(path)
      @system_root = system_root
    end

    def ruby(folder) = File.join(app(folder), "ruby", "bin", "ruby.exe")

    def program(folder) = "#{super}.exe"

    # The program is no batch file, so it gets every word that a file's name on
    # Windows can have, and the rest of these too.
    def words = AppCheck::WORDS - ["a\"b", "a|b", "<c>", "*.rb"]

    private def name = File.basename(path, ".zip")

    # Git for Windows puts a tar first on its shell's PATH that can't read a
    # zip file.
    private def tar = File.join(@system_root, "System32", "tar.exe")
  end
end
