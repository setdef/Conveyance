# frozen_string_literal: true

require "bundler/gem_tasks"

require "rdoc/task"
RDoc::Task.new do |rdoc|
  rdoc.rdoc_dir = ENV["RDOC_OUTPUT"] || "tmp/rdoc"
  rdoc.rdoc_files.include("lib/**/*.rb", "sig/**/*.rbs", "README.md")
end

# Import shared quality tasks (owned by ruby_quality) plus per-repo tasks.
Dir.glob("tasks/**/*.rake").each { |r| import r }

# Default runs gates only, never fixers.
task default: %w[bundle:frozen test:ruby mutation rubocop rubycritic steep rdoc:coverage reuse:lint]
