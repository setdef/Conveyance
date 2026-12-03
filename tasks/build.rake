# frozen_string_literal: true

require "tmpdir"

# The Fledge build: Fledge's bundle is in build/, so that the app
# doesn't carry Fledge, and the app leaves out the contributors' groups.
FLEDGE_ENV = {
  "BUNDLE_GEMFILE" => File.expand_path("../build/Gemfile", __dir__),
  "BUNDLE_WITHOUT" => "development:test:check",
}.freeze

# Where Fledge writes the builds: tmp/ is ignored by Git and left out by RuboCop.
BUILD_OUT = File.expand_path("../tmp/dist", __dir__)

desc "Build the app for this computer with Fledge, into tmp/dist"
task :build do
  # The build runs outside the project's bundle, which `bundle exec rake`
  # put in the environment, and takes Fledge's from FLEDGE_ENV.
  Bundler.with_unbundled_env do
    sh FLEDGE_ENV, "bundle", "install", chdir: "build"
    sh FLEDGE_ENV, "bundle", "exec", "fledge", "build", "--out", BUILD_OUT, "..", chdir: "build"
  end
end

desc "Run the built app with nothing on PATH, and check that it prints what exe/conveyance prints"
task "build:check" do
  app = Dir[File.join(BUILD_OUT, "*", "conveyance{,.exe}")].first || abort("rake build:check: no app in tmp/dist; run rake build")
  expected = IO.popen([RbConfig.ruby, "exe/conveyance"], err: %i[child out], &:read)
  expected_status = $?.exitstatus
  Dir.mktmpdir do |empty|
    # An empty PATH hides Ruby from a lookup through PATH only, so the
    # app that falls back on a Ruby outside itself fails on a computer
    # that has none: CI's smoke test runs the archive on one.
    Bundler.with_unbundled_env do
      actual = IO.popen({ "PATH" => empty }, [File.expand_path(app)], err: %i[child out], &:read)
      abort "rake build:check: #{app} exited with #{$?.exitstatus}, not #{expected_status}:\n#{actual}" unless $?.exitstatus == expected_status
      abort "rake build:check: #{app} printed:\n#{actual}" unless actual == expected

      puts "#{app}: starts with an empty PATH and prints what exe/conveyance prints"
    end
  end
end
