# frozen_string_literal: true

# ruby tasks/check_archive.rb ARCHIVE
#
# Unpacks an app's archive, as `rake build` writes it, and checks the app with
# AppCheck, with nothing in its environment but an empty PATH. Run it on a
# computer that didn't build the app, so that nothing the build left there can
# stand in for something the archive lacks.

require "tmpdir"
require_relative "app_check"
require_relative "archive"

archive = Archive.at(File.expand_path(ARGV.fetch(0)))
version = File.read(File.expand_path("../lib/conveyance/version.rb", __dir__))[/VERSION = "([^"]+)"/, 1]
help = File.read(File.expand_path("help.txt", __dir__))

Dir.mktmpdir do |folder|
  system(*archive.unpack(folder), exception: true)
  empty = File.join(folder, "empty")
  Dir.mkdir(empty)
  cleared = { environment: { "PATH" => empty }, unsetenv_others: true }
  # The Ruby in the archive says what it is, and --version has to repeat it.
  ruby = AppCheck::Run.new([archive.ruby(folder), "-e", "print RUBY_DESCRIPTION"], **cleared).call(folder).first
  abort "#{archive.path}: its Ruby isn't built for #{archive.platform}: #{ruby}" unless ruby.include?("[#{archive.platform}")

  app = AppCheck::Run.new([archive.program(folder)], **cleared)
  stop = archive.ctrl_c(folder, **cleared)
  AppCheck.new(app:, stop:, interrupted: archive.interrupted, version:, ruby:, help:, words: archive.words).call
  puts "#{archive.path}: lists, moves, and stops at Ctrl-C on #{ruby}"
rescue AppCheck::Failure => failure
  abort "#{archive.path}: #{failure.message}"
end
