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
Minitest::TestTask.create do |t|
  t.test_globs = ["test/**/*.rb"]
end

RuboCop::RakeTask.new

# The tasks that build the app, check the bundle, and run each other gate.
Dir.glob("tasks/**/*.rake").each { |r| import r }

# The gate runs checks only, never fixers. Mutation testing comes first and
# alone, because it uses every processor and gives each mutant a time limit.
desc "Run every check"
task :default do
  failed = Checks.new.failures(
    first: "mutation",
    at_once: %w[bundle:frozen test rubocop rubycritic steep rdoc:coverage conveyance reuse alibi crosslint cutter site]
  )
  abort "\nThe gate failed: #{failed.join(', ')}. To run one check alone: bundle exec rake #{failed.first}" if failed.any?
end
