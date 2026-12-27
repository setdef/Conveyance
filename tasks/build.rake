# frozen_string_literal: true

require "tmpdir"
require_relative "app_check"
require_relative "gem_platform"
require_relative "jsdoc_check"
require_relative "typescript_packages"

# Where Fledge writes the builds: tmp/ is ignored by Git and left out by RuboCop.
BUILD_OUT = File.expand_path("../tmp/dist", __dir__)

desc "Build the app for this computer with Fledge, into tmp/dist"
task :build do
  # fledge runs on its own Ruby, so it takes nothing of the bundle that
  # `bundle exec rake` put in the environment.
  Bundler.with_unbundled_env { sh "fledge", "build", "--out", BUILD_OUT }
  Dir[File.join(BUILD_OUT, "*.gem")].each { |gem| GemPlatform.new(gem).normalize }
end

# The path of the app that `rake build` built.
def built_app = File.expand_path(Dir[File.join(BUILD_OUT, "*", "conveyance{,.exe}")].first || abort("rake build:check: no app in tmp/dist; run rake build"))

desc "Check the built app: its help, and that it moves the comments of a JavaScript project"
task "build:check" => ["build:check:help", "build:check:jsdoc"]

desc "Run the built app with nothing on PATH, and check that its --help is that of exe/conveyance"
task "build:check:help" do
  app = built_app
  expected = IO.popen([RbConfig.ruby, "exe/conveyance", "--help"], err: %i[child out], &:read)
  expected_status = $?.exitstatus
  Dir.mktmpdir do |empty|
    # An empty PATH hides Ruby from a lookup through PATH only, and the
    # computer that built the app has more that the app could lean on.
    # tasks/check_app.rb checks an archive on one that didn't.
    Bundler.with_unbundled_env do
      actual = IO.popen({ "PATH" => empty }, [app, "--help"], err: %i[child out], &:read)
      abort "rake build:check: #{app} exited with #{$?.exitstatus}, not #{expected_status}:\n#{actual}" unless $?.exitstatus == expected_status
      abort "rake build:check: #{app} printed:\n#{actual}" unless actual == expected

      puts "#{app}: starts with an empty PATH and prints what exe/conveyance prints"
    end
  end
end

desc "Move the comments of a JavaScript project with the built app, and check the files after it"
task "build:check:jsdoc" do
  node = File.dirname(IO.popen(%w[node -p process.execPath], &:read).chomp)
  TypeScriptPackages.pinned.each do |typescript|
    app = AppCheck::Run.new([built_app], environment: { "PATH" => node })
    Bundler.with_unbundled_env { JsdocCheck.new(app:, typescript:).call }
    puts "#{built_app}: moves the comments of a JavaScript project that has TypeScript #{typescript.version}"
  end
end
