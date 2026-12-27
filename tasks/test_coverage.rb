# frozen_string_literal: true

require "fileutils"
require "rbconfig"
require "simplecov"

# The coverage of +files+, those of lib/ that the tests of +area+ answer for.
class TestCoverage
  # Measures from here on. +part+ says which part of an area's tests the process
  # runs. TestParts sets it, and the part then only stores what it found.
  def self.start(part = ENV.fetch("TEST_PART", nil))
    SimpleCov.start do |config|
      measure(config, "lib/**/*.rb")
      part ? store(config, part) : demand(config)
    end
  end

  def self.measure(config, *files)
    # A deprecated SimpleCov setting raises instead of warning.
    config.deprecations(:raise)
    config.cover(*files)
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
    config.coverage_dir(File.join("coverage", part))
    config.formatter(false)
  end

  private_class_method :store

  def initialize(area, files)
    @area = area
    @folder = File.join("coverage", area)
    @files = files
  end

  # Forgets what earlier runs stored.
  def clear = FileUtils.rm_rf(@folder)

  # Runs +total+, and ends the process when the coverage is too little. SimpleCov
  # keeps its settings as long as a process runs, and would demand the files of
  # an area that came before too, so each area gets a process. The names of its
  # files go through a pipe, since Windows limits the length of a command line.
  def check(count)
    program = "TestCoverage.new(ARGV.first, $stdin.read.split(%(\\n))).total(Integer(ARGV.last))"
    IO.popen([RbConfig.ruby, "-r", File.expand_path(__FILE__), "-e", program, @area, count.to_s], "w") { |total| total.puts(@files) }
    abort "\nThe coverage of the tests of #{@area} failed its check" unless $?.success?
  end

  # Adds up what +count+ parts stored, prints it, and ends the process when it is
  # too little. A part that stored nothing never counts as one without coverage.
  def total(count)
    results = Dir["#{@folder}/*/.resultset.json"]
    abort "Only #{results.size} of #{count} parts of the tests stored their coverage" unless results.size == count

    SimpleCov.collate(results) do |config|
      self.class.measure(config, *@files)
      self.class.demand(config)
      config.coverage_dir(@folder)
    end
  end
end
