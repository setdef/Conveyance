# frozen_string_literal: true

require "bundler/gem_tasks"
require "rdoc/task"
require "rubocop/rake_task"
require_relative "tasks/gate"

RDoc::Task.new do |rdoc|
  rdoc.rdoc_dir = ENV["RDOC_OUTPUT"] || "tmp/rdoc"
  rdoc.rdoc_files.include("lib/**/*.rb", "sig/**/*.rbs")
end

RuboCop::RakeTask.new

# The tasks that build the app, check the bundle, and run each other gate.
Dir.glob("tasks/**/*.rake").each { |r| import r }

# The gate runs checks only, never fixers. Mutation testing isn't one of them,
# since its time grows with every file of lib/. `rake mutation` runs it.
desc "Run every check"
task(:default) { exit 1 unless Gate.new.pass? }
