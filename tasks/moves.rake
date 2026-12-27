# frozen_string_literal: true

# Not part of the gate, since it takes minutes. CI's job `moves` runs it, and a
# release waits for that.
desc "Move the comments of many real and made-up projects, and fail when one loses a word"
task :moves do
  require_relative "moves/check"
  require_relative "moves/gems"
  require_relative "moves/made_up_ruby"

  projects = [Moves::MadeUpRuby.new(seed: 1, files: 40, comments: 100), Moves::Gems.new].flat_map(&:projects)
  exit 1 unless Moves::Check.new(projects).pass?
end
