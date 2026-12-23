# frozen_string_literal: true

require "bundler/gem_tasks"
require "minitest/test_task"
require "rdoc/task"
require "rubocop/rake_task"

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

# Default runs gates only, never fixers.
task default: %w[bundle:frozen test mutation rubocop rubycritic steep rdoc:coverage conveyance reuse alibi crosslint cutter site]
