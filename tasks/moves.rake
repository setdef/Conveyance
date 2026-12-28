# frozen_string_literal: true

# Not part of the gate, since it takes minutes. CI's job `moves` runs it, and a
# release waits for that. The packages from npm and the C and
# C++ projects take MISE_ENV=moves mise install.
desc "Move the comments of many real and made-up projects, and fail when one loses a word"
task :moves do
  require_relative "moves/check"
  require_relative "moves/c_projects"
  require_relative "moves/downloads"
  require_relative "moves/gems"
  require_relative "moves/made_up_javascript"
  require_relative "moves/made_up_ruby"
  require_relative "moves/npm_packages"
  require_relative "typescript_packages"

  homes = TypeScriptPackages.pinned.map(&:home)
  packages = Moves::NpmPackages.installed
  # The real C and C++ projects take longest, so they start first.
  sources = [
    Moves::CProjects.new(Moves::Downloads.folders(Moves::CProjects::NAMES)),
    Moves::MadeUpRuby.new(seed: 1, files: 40, comments: 100),
    Moves::MadeUpJavaScript.new(seed: 1, files: 300, homes:),
    *homes.map { |home| Moves::NpmPackages.new(packages, home:) },
    Moves::Gems.new,
  ]
  exit 1 unless Moves::Check.new(sources.flat_map(&:projects)).pass?
end
