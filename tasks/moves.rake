# frozen_string_literal: true

# Not part of the gate, since it takes minutes. CI's job `moves` runs it, and a
# release waits for that. The packages from npm take MISE_ENV=moves mise install.
desc "Move the comments of many real and made-up projects, and fail when one loses a word"
task :moves do
  require_relative "moves/check"
  require_relative "moves/gems"
  require_relative "moves/made_up_javascript"
  require_relative "moves/made_up_ruby"
  require_relative "moves/npm_packages"
  require_relative "typescript_packages"

  homes = TypeScriptPackages.pinned.map(&:home)
  packages = Moves::NpmPackages.installed
  sources = [
    Moves::MadeUpRuby.new(seed: 1, files: 40, comments: 100),
    Moves::MadeUpJavaScript.new(seed: 1, files: 300, homes:),
    *homes.map { |home| Moves::NpmPackages.new(packages, home:) },
    Moves::Gems.new,
  ]
  exit 1 unless Moves::Check.new(sources.flat_map(&:projects)).pass?
end
