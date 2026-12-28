# frozen_string_literal: true

require "rbconfig"
require_relative "change"
require_relative "checks"

# The checks before a commit and a push. CI runs every check, so the gate leaves
# out those that a change can hardly fail, and says which. So it stays at about a
# minute as the project grows.
class Gate
  # A Rake task that checks the project. +proof+ is the proof of its Check.
  # +reads+ matches the files that decide its result. A step without it runs
  # after every change, because it takes seconds or reads files of every kind.
  Step = Data.define(:task, :proof, :reads) do
    def initialize(task:, proof:, reads: nil) = super

    def check(rake) = Check.new(name: task, command: [*rake, task], proof:)

    def called_for_by?(files) = reads.nil? || files.any?(reads)
  end

  # alibi prints a line for each of its rules.
  ALIBI = Dir.children(File.expand_path("../.config/alibi", __dir__)).map { |rule| "(?=.*#{Regexp.escape(rule)}: passed)" }.join

  # What SimpleCov prints last, once an area's tests have run each line of its code.
  COVERED = /^Branch coverage: .*\(100\.00%\)/

  STEPS = [
    Step.new(task: "bundle:frozen", proof: /Bundle complete!/),
    Step.new(task: "test:lib", proof: COVERED),
    Step.new(task: "test:javascript", proof: COVERED, reads: %r{\A(?:(?:lib|test)/conveyance/javascript|test/[^/]+\z|tasks/(?:typescript_packages|test_\w+)\.rb\z)}),
    Step.new(task: "test:doxygen", proof: COVERED, reads: %r{\A(?:(?:lib|test)/conveyance/doxygen|test/[^/]+\z|tasks/moves/\w+\.rb\z|(?:test/)?tasks/(?:test_\w+|app_check|move_check|doxygen_check(?:_test)?)\.rb\z)}),
    Step.new(task: "test:tasks", proof: /^Every test passed/, reads: %r{\A(?:tasks/|exe/|test/tasks/|\.github/workflows/|test/[^/]+\z|[^/]+\.kdl\z)}),
    Step.new(task: "rubocop", proof: /no offenses detected/),
    Step.new(task: "rubycritic", proof: /Score: /, reads: %r{\A(?:exe|lib|sig)/}),
    Step.new(task: "steep", proof: /No type error detected/, reads: %r{\A(?:(?:lib|sig|steep)/|Steepfile\z)}),
    Step.new(task: "rdoc:coverage", proof: /100\.00% documented/, reads: %r{\A(?:(?:lib|sig)/|\.document\z)}),
    Step.new(task: "conveyance", proof: /every doc comment is on its declaration/, reads: %r{\A(?:(?:exe|lib|sig|\.config/conveyance)/|\.document\z)}),
    Step.new(task: "references", proof: /up to date/),
    Step.new(task: "reuse", proof: /Your project is compliant/),
    Step.new(task: "notices", proof: /up to date/),
    Step.new(task: "alibi", proof: /\A#{ALIBI}/m),
    Step.new(task: "crosslint", proof: /no violations/),
    Step.new(task: "cutter", proof: /No problems in/),
    Step.new(task: "site", proof: /The site was built/),
  ].freeze

  # What decides how every check runs.
  SHARED = %r{\A(?:Gemfile(?:\.lock)?|[^/]+\.gemspec|mise[^/]*\.toml|Rakefile|tasks/.+\.rake)\z}

  ALWAYS_LEFT = <<~TEXT
    Left for CI after every change, since they take minutes or another computer:
      building and checking the app: bundle exec rake build build:check
      moving the comments of other projects: mise --env moves exec -- bundle exec rake moves
      the tests on another system: bundle exec rake test, there
  TEXT

  # +change+ is a Change, or nil to run every check whatever changed. +rake+ is
  # the command that runs the task whose name follows it.
  def initialize(change, steps: STEPS, rake: [RbConfig.ruby, Gem.bin_path("rake", "rake")])
    @change = change
    @steps = steps
    @rake = rake
  end

  # Runs the checks that the change calls for, and returns whether they passed.
  # The last lines say what the gate left, and which checks failed. They go where
  # the checks print, because a CI job's log can have what goes to standard error
  # in the middle of a check's output.
  def pass?
    failed = Checks.new(chosen.map { |step| step.check(@rake) }).failures.map(&:name)
    puts report
    puts "\nThe gate failed: #{failed.join(', ')}. To run one check alone: bundle exec rake #{failed.first}" if failed.any?
    failed.empty?
  end

  # The steps that the change calls for.
  def chosen = every? ? @steps : @steps.select { |step| step.called_for_by?(files) }

  # What the gate left for CI, why, and how to run it, a paragraph for each reason.
  def report
    left = (@steps - chosen).map(&:task)
    [
      ("Every check ran, because #{@unknown}" if @unknown),
      ("Left for CI, since your change touches nothing that they read: #{left.join(', ')}.\n  To run them now: bundle exec rake #{left.join(' ')}" if left.any?),
      (ALWAYS_LEFT if @change),
    ].compact.map { "\n#{it}" }
  end

  private def every? = files.nil? || files.any?(SHARED)

  # The files that the change touches, or nil when nothing says which.
  private def files
    @files ||= @change&.files unless @unknown
  rescue Change::Unknown => e
    @unknown = e.message
    nil
  end
end
