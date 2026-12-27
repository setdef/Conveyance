# frozen_string_literal: true

require "rbconfig"
require_relative "checks"

# The checks before a commit and a push.
class Gate
  # A Rake task that checks the project. +proof+ is the proof of its Check.
  Step = Data.define(:task, :proof) do
    def check(rake) = Check.new(name: task, command: [*rake, task], proof:)
  end

  # alibi prints a line for each of its rules.
  ALIBI = Dir.children(File.expand_path("../.config/alibi", __dir__)).map { |rule| "(?=.*#{Regexp.escape(rule)}: passed)" }.join

  STEPS = [
    Step.new(task: "bundle:frozen", proof: /Bundle complete!/),
    Step.new(task: "test:lib", proof: /^Branch coverage: .*\(100\.00%\)/),
    Step.new(task: "test:tasks", proof: /^Every test passed/),
    Step.new(task: "rubocop", proof: /no offenses detected/),
    Step.new(task: "rubycritic", proof: /Score: /),
    Step.new(task: "steep", proof: /No type error detected/),
    Step.new(task: "rdoc:coverage", proof: /100\.00% documented/),
    Step.new(task: "conveyance", proof: /every doc comment is on its declaration/),
    Step.new(task: "references", proof: /up to date/),
    Step.new(task: "reuse", proof: /Your project is compliant/),
    Step.new(task: "notices", proof: /up to date/),
    Step.new(task: "alibi", proof: /\A#{ALIBI}/m),
    Step.new(task: "crosslint", proof: /no violations/),
    Step.new(task: "cutter", proof: /No problems in/),
    Step.new(task: "site", proof: /The site was built/),
  ].freeze

  # +rake+ is the command that runs the task whose name follows it.
  def initialize(steps: STEPS, rake: [RbConfig.ruby, Gem.bin_path("rake", "rake")])
    @steps = steps
    @rake = rake
  end

  # Runs the checks, and returns whether they passed. The last line says which
  # failed. It goes where the checks print, because a CI job's log can have what
  # goes to standard error in the middle of a check's output.
  def pass?
    failed = Checks.new(@steps.map { |step| step.check(@rake) }).failures.map(&:name)
    puts "\nThe gate failed: #{failed.join(', ')}. To run one check alone: bundle exec rake #{failed.first}" if failed.any?
    failed.empty?
  end
end
