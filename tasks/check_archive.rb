# frozen_string_literal: true

# ruby tasks/check_archive.rb ARCHIVE
#
# Unpacks an app's archive, as `rake build` writes it, and checks the app with
# AppCheck, with nothing in its environment but an empty PATH. Run it on a
# computer that didn't build the app, so that nothing the build left there can
# stand in for something the archive lacks.

require "tmpdir"
require_relative "app_check"
require_relative "ctrl_c"

archive = File.expand_path(ARGV.fetch(0))
name = File.basename(archive, ".tar.gz")
platform = name.delete_prefix("Conveyance-")
version = File.read(File.expand_path("../lib/conveyance/version.rb", __dir__))[/VERSION = "([^"]+)"/, 1]

Dir.mktmpdir do |folder|
  system("tar", "-xzf", archive, "-C", folder, exception: true)
  empty = File.join(folder, "empty")
  Dir.mkdir(empty)
  cleared = { environment: { "PATH" => empty }, unsetenv_others: true }
  unpacked = File.join(folder, name)
  # The Ruby in the archive says what it is, and --version has to repeat it.
  ruby = AppCheck::Run.new([File.join(unpacked, "bin", "ruby"), "-e", "print RUBY_DESCRIPTION"], **cleared).call(folder).first
  abort "#{archive}: its Ruby isn't built for #{platform}: #{ruby}" unless ruby.include?("[#{platform}")

  command = [File.join(unpacked, "conveyance")]
  app = AppCheck::Run.new(command, **cleared)
  # On macOS and Linux, the signal itself ends the app.
  AppCheck.new(app:, stop: CtrlC.new(command, **cleared), interrupted: "SIGINT", version:, ruby:).call
  puts "#{archive}: lists, moves, and stops at Ctrl-C on #{ruby}"
rescue AppCheck::Failure => failure
  abort "#{archive}: #{failure.message}"
end
