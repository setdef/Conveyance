# frozen_string_literal: true

# ruby tasks/check_app.rb FILE
#
# Installs the app from FILE, which is an archive, a gem, or a package for npm
# as `rake build` writes it. Checks its notices with AppNotices, and the app with
# AppCheck, with nothing of the computer's environment. Run it on a computer that
# didn't build the app, so that nothing the build left there can stand in for
# something the file lacks. For a package for npm, FILE is the package of the
# computer's platform, and the main package and those of other platforms are
# beside it.

require "tmpdir"
require_relative "app_check"
require_relative "app_file"
require_relative "app_notices"

app_file = AppFile.at(File.expand_path(ARGV.fetch(0)))
version = File.read(File.expand_path("../lib/conveyance/version.rb", __dir__))[/VERSION = "([^"]+)"/, 1]
help = File.read(File.expand_path("help.txt", __dir__))

begin
  Dir.mktmpdir do |folder|
    app_file.install(folder)
    AppNotices.new(app_file.app(folder)).check
    cleared = { environment: app_file.environment(folder), unsetenv_others: true }
    # The app's Ruby says what it is, and --version has to repeat it.
    ruby = AppCheck::Run.new([app_file.ruby(folder), "-e", "print RUBY_DESCRIPTION"], **cleared).call(folder).first
    raise AppCheck::Failure, "its Ruby isn't built for #{app_file.platform}: #{ruby}" unless ruby.include?("[#{app_file.platform}")

    app = AppCheck::Run.new(app_file.command(folder), **cleared)
    stop = app_file.ctrl_c(folder, **cleared)
    AppCheck.new(app:, stop:, interrupted: app_file.interrupted, version:, ruby:, help:, words: app_file.words).call
    puts "#{app_file.path}: has its notices, lists, moves, and stops at Ctrl-C on #{ruby}"
  end
rescue AppCheck::Failure => failure
  abort "#{app_file.path}: #{failure.message}"
end
