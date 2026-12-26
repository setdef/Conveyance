# frozen_string_literal: true

require "tmpdir"

# Where Fledge writes the builds: tmp/ is ignored by Git and left out by RuboCop.
BUILD_OUT = File.expand_path("../tmp/dist", __dir__)

desc "Build the app for this computer with Fledge, into tmp/dist"
task :build do
  # fledge runs on its own Ruby, so it takes nothing of the bundle that
  # `bundle exec rake` put in the environment. BUNDLE_WITHOUT leaves the
  # contributors' groups out of the app.
  Bundler.with_unbundled_env do
    sh({ "BUNDLE_WITHOUT" => "development:test:check" }, "fledge", "build", "--out", BUILD_OUT)
  end
end

desc "Run the built app with nothing on PATH, and check that its --help is that of exe/conveyance"
task "build:check" do
  app = Dir[File.join(BUILD_OUT, "*", "conveyance{,.exe}")].first || abort("rake build:check: no app in tmp/dist; run rake build")
  expected = IO.popen([RbConfig.ruby, "exe/conveyance", "--help"], err: %i[child out], &:read)
  expected_status = $?.exitstatus
  Dir.mktmpdir do |empty|
    # An empty PATH hides Ruby from a lookup through PATH only, and the
    # computer that built the app has more that the app could lean on.
    # tasks/check_archive.rb checks an archive on one that didn't.
    Bundler.with_unbundled_env do
      actual = IO.popen({ "PATH" => empty }, [File.expand_path(app), "--help"], err: %i[child out], &:read)
      abort "rake build:check: #{app} exited with #{$?.exitstatus}, not #{expected_status}:\n#{actual}" unless $?.exitstatus == expected_status
      abort "rake build:check: #{app} printed:\n#{actual}" unless actual == expected

      puts "#{app}: starts with an empty PATH and prints what exe/conveyance prints"
    end
  end
end
