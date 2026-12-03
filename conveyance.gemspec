# frozen_string_literal: true

require_relative "lib/conveyance/version"

Gem::Specification.new do |spec|
  spec.name = "conveyance"
  spec.version = Conveyance::VERSION
  spec.authors = ["setdef"]
  spec.email = ["kerrick@setdef.com"]
  spec.summary = "Moves each doc comment onto the signature it documents, and keeps it there."
  spec.description = spec.summary
  spec.license = "MIT"

  spec.required_ruby_version = ">= 4.1.0.a"

  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "exe/*", "README.md", "CHANGELOG.md", "AGENTS.md", "LICENSES/*"]
  spec.bindir = "exe"
  spec.executables = ["conveyance"]
  spec.require_paths = ["lib"]
end
