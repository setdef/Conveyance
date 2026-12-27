# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = "conveyance"
  # Bundler evaluates this file before the tests start SimpleCov, so it reads
  # the version as text. Requiring lib/conveyance/version would run its lines
  # before coverage measures them.
  spec.version = File.read(File.expand_path("lib/conveyance/version.rb", __dir__))[/VERSION = "([^"]+)"/, 1]
  spec.authors = ["setdef"]
  spec.email = ["kerrick@setdef.com"]
  spec.summary = "Moves each doc comment onto the signature it documents, and keeps it there."
  spec.description = spec.summary
  spec.license = "MIT"

  spec.required_ruby_version = ">= 4.1.0"

  spec.files = Dir["conveyance.schema.kdl", "conveyance.usage.kdl", "lib/**/*.{rb,mjs}", "sig/**/*.rbs", "exe/*", "README.md", "CHANGELOG.md", "AGENTS.md", "LICENSES/*"]
  spec.bindir = "exe"
  spec.executables = ["conveyance"]
  spec.require_paths = ["lib"]

  spec.add_dependency "ferro-kdl", "~> 0.6"
  spec.add_dependency "ferro-usage_lib", "~> 0.12"
  spec.add_dependency "rbs", "~> 4.4"
  # 8.2 documents the methods after a bare module_function as a reader calls
  # them, as singleton methods.
  spec.add_dependency "rdoc", "~> 8.2"
  # Reads what Doxygen writes.
  spec.add_dependency "rexml", "~> 3.5"
  # Yarn's Plug'n'Play keeps a project's TypeScript in a zip file.
  spec.add_dependency "rubyzip", "~> 3.9"
end
