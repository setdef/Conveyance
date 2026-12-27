# frozen_string_literal: true

require "fileutils"
require "simplecov"

# How the tests' coverage of lib/ is measured, and what it has to be.
module TestCoverage
  PARTS = "coverage/parts"

  # Measures from here on. A process that TestParts started runs a part of the
  # tests, so it only stores what it found.
  def self.start(part = ENV.fetch("TEST_PART", nil))
    SimpleCov.start do |config|
      measure(config)
      part ? store(config, part) : demand(config)
    end
  end

  # Forgets what earlier runs stored.
  def self.clear = FileUtils.rm_rf(PARTS)

  # Adds up what +count+ parts stored, prints it, and ends the process when it is
  # too little. A part that stored nothing never counts as one without coverage.
  def self.total(count)
    results = Dir["#{PARTS}/*/.resultset.json"]
    abort "Only #{results.size} of #{count} parts of the tests stored their coverage" unless results.size == count

    SimpleCov.collate(results) do |config|
      measure(config)
      demand(config)
    end
  end

  def self.measure(config)
    # A deprecated SimpleCov setting raises instead of warning.
    config.deprecations(:raise)
    config.cover("lib/**/*.rb")
    config.enable_coverage(:branch)
  end

  def self.demand(config)
    config.minimum_coverage(line: 100, branch: 100)
    config.coverage(:line) { minimum(100, per: :file) }
    config.coverage(:branch) { minimum(100, per: :file) }
    # Merging would add the coverage of an earlier run, named differently, to
    # this run's, and report lines no test in this run executes.
    config.merging(false)
    config.refuse_coverage_drop
  end

  def self.store(config, part)
    config.command_name("part #{part}")
    config.coverage_dir("#{PARTS}/#{part}")
    config.formatter(false)
  end

  private_class_method :measure, :demand, :store
end
