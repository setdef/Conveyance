# frozen_string_literal: true

require "rbconfig"
require_relative "app_check"

# What Windows changes for an app, however a person installed it.
module WindowsApp
  # A batch file, which is the command of a gem and of a package for npm, has
  # cmd.exe read these as its own.
  BATCH_WORDS = (AppCheck::WORDS - ["%PATH%", "a\"b", "a&b", "a|b", "a^b", "<c>", "*.rb"]).freeze

  def ctrl_c(folder, **)
    AppCheck::Run.new([RbConfig.ruby, File.join(__dir__, "press_ctrl_c.rb"), *command(folder)], **)
  end

  # Windows has no ending by a signal, so the app exits with 128 and SIGINT's
  # number.
  def interrupted = 130

  def words = BATCH_WORDS
end
