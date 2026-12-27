# frozen_string_literal: true

require "rbconfig"
require_relative "app_check"
require_relative "ctrl_c"

# An app's archive, as `fledge build` writes it: one folder named like the
# archive, with the app for one platform. This is one for macOS or Linux.
class Archive
  def self.at(path) = (path.end_with?(".zip") ? Windows : self).new(path)

  attr_reader :path

  def initialize(path)
    @path = path
  end

  def platform = name.delete_prefix("Conveyance-")

  # The command that unpacks the archive into +folder+.
  def unpack(folder) = [tar, "-xf", path, "-C", folder]

  # The Ruby that the app unpacked into +folder+ runs on.
  def ruby(folder) = File.join(folder, name, "bin", "ruby")

  def program(folder) = File.join(folder, name, "conveyance")

  # What presses Ctrl-C while the app unpacked into +folder+ prints. +options+
  # are Process.spawn's.
  def ctrl_c(folder, **) = CtrlC.new([program(folder)], **)

  # How Ctrl-C ends the app: on macOS and Linux, the signal itself does.
  def interrupted = "SIGINT"

  # The words of AppCheck::WORDS that reach the app as they are.
  def words = AppCheck::WORDS

  private def name = File.basename(path, ".tar.gz")

  private def tar = "tar"

  # One for Windows.
  class Windows < self
    def initialize(path, system_root: ENV.fetch("SystemRoot", nil))
      super(path)
      @system_root = system_root
    end

    def ruby(folder) = File.join(folder, name, "ruby", "bin", "ruby.exe")

    def program(folder) = "#{super}.exe"

    def ctrl_c(folder, **)
      AppCheck::Run.new([RbConfig.ruby, File.join(__dir__, "press_ctrl_c.rb"), program(folder)], **)
    end

    # Windows has no ending by a signal, so the app exits with 128 and SIGINT's number.
    def interrupted = 130

    # The program is no batch file, so it gets every word that a file's name on
    # Windows can have, and the rest of these too.
    def words = AppCheck::WORDS - ["a\"b", "a|b", "<c>", "*.rb"]

    private def name = File.basename(path, ".zip")

    # Git for Windows puts a tar first on its shell's PATH that can't read a
    # zip file.
    private def tar = File.join(@system_root, "System32", "tar.exe")
  end
end
