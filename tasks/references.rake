# frozen_string_literal: true

require_relative "references"

REFERENCES = File.expand_path("..", __dir__)

desc "Fail when a reference page differs from what its specification says"
task :references do
  stale = References.new(REFERENCES).stale
  abort "rake references: a specification or a template changed, and these are as before, or somebody edited them: #{stale.join(', ')}. Run bundle exec rake references:write, and commit what it writes." if stale.any?
  puts "The reference pages are up to date"
end

desc "Write the reference pages from conveyance.usage.kdl and conveyance.schema.kdl"
task("references:write") { References.new(REFERENCES).write }
