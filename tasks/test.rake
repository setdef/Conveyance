# frozen_string_literal: true

require_relative "checks"
require_relative "test_parts"

# Every Ruby file under test/ runs, so no test is left out for its name.
namespace :test do
  run = lambda do |files|
    checks = TestParts.new(files).checks
    failures = Checks.new(checks).failures
    abort "\nTests failed in #{failures.size} of #{checks.size} parts" if failures.any?
    checks.size
  end

  desc "Run the tests of all but the Rake tasks, and fail when they don't run every line and branch of lib/"
  task :lib do
    require_relative "test_coverage"
    TestCoverage.clear
    TestCoverage.total(run.call(Dir["test/**/*.rb"] - Dir["test/tasks/**/*.rb"]))
  end

  desc "Run the tests of the Rake tasks"
  task :tasks do
    run.call(Dir["test/tasks/**/*.rb"])
    puts "\nEvery test passed"
  end
end

desc "Run every test"
task test: %w[test:lib test:tasks]
