# frozen_string_literal: true

require "bundler/gem_tasks"
require "minitest/test_task"
require "rdoc/task"
require "rubocop/rake_task"
require_relative "tasks/checks"

RDoc::Task.new do |rdoc|
  rdoc.rdoc_dir = ENV["RDOC_OUTPUT"] || "tmp/rdoc"
  rdoc.rdoc_files.include("lib/**/*.rb", "sig/**/*.rbs", "README.md")
end

# Every Ruby file under test/ runs, so no test is left out for its name.
# A warning of Ruby's raises, so that it fails the run. Minitest loads this
# before any test file, and so before Ruby reads one.
Minitest::TestTask.create do |t|
  t.test_globs = ["test/**/*.rb"]
  t.framework = %(require "minitest/autorun"; require "minitest/error_on_warning")
end

RuboCop::RakeTask.new

# The tasks that build the app, check the bundle, and run each other gate.
Dir.glob("tasks/**/*.rake").each { |r| import r }

# The gate runs checks only, never fixers. Mutation testing isn't one of them,
# since its time grows with every file of lib/. `rake mutation` runs it.
desc "Run every check"
task :default do
  passed = Checks.new.pass?(%w[bundle:frozen test rubocop rubycritic steep rdoc:coverage conveyance reuse notices alibi crosslint cutter site])
  exit 1 unless passed
end
