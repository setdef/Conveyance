# frozen_string_literal: true

# ruby tasks/check_app.rb [--doxygen] FILE [TYPESCRIPT...]
#
# Installs the app from FILE, which is an archive, a gem, or a package for npm
# as `rake build` writes it. Checks its notices with AppNotices, and the app with
# AppCheck, with nothing of the computer's environment. Run it on a computer that
# didn't build the app, so that nothing the build left there can stand in for
# something the file lacks. For a package for npm, FILE is the package of the
# computer's platform, and the main package and those of other platforms are
# beside it.
#
# With a TYPESCRIPT, also checks with JsdocCheck that the app moves JSDoc
# comments, which takes Node.js on PATH. Each is the folders of one version's
# packages, TypeScript's own first, separated as folders on PATH are.
#
# With --doxygen, also checks with DoxygenCheck that the app moves Doxygen
# comments, with the Doxygen on PATH.

require "tmpdir"
require_relative "app_check"
require_relative "app_file"
require_relative "app_notices"
require_relative "doxygen_check"
require_relative "environment"
require_relative "jsdoc_check"
require_relative "typescript_packages"

doxygen = ARGV.delete("--doxygen")
app_file = AppFile.at(File.expand_path(ARGV.fetch(0)))
version = File.read(File.expand_path("../lib/conveyance/version.rb", __dir__))[/VERSION = "([^"]+)"/, 1]
help = File.read(File.expand_path("help.txt", __dir__))
typescripts = ARGV.drop(1).map { |folders| TypeScriptPackages.new(folders.split(File::PATH_SEPARATOR)) }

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
    on_path = -> (name) { Environment.program(name, path: ENV.fetch("PATH"), extensions: [".exe", ""]) }
    # The app, finding on PATH the folder of +program+ and nothing else of the computer's.
    app_beside = lambda do |program|
      environment = Environment.adding(File.dirname(program), app_file.environment(folder))
      AppCheck::Run.new(app_file.command(folder), environment:, unsetenv_others: true)
    end

    if doxygen
      program = on_path.call("doxygen")
      DoxygenCheck.new(app: app_beside.call(program)).call
      puts "#{app_file.path}: moves Doxygen comments with Doxygen #{IO.popen([program, '--version'], &:read)[/\A[\d.]+/]}"
    end
    next if typescripts.empty?

    javascript = app_beside.call(on_path.call("node"))
    typescripts.each do |typescript|
      JsdocCheck.new(app: javascript, typescript:).call
      puts "#{app_file.path}: moves JSDoc comments with TypeScript #{typescript.version}"
    end
  end
rescue AppCheck::Failure => failure
  abort "#{app_file.path}: #{failure.message}"
end
