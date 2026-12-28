# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/gate"

class GateTest < Minitest::Test
  # What differs from trunk, without a repository.
  Changed = Struct.new(:files)

  # A change that git can't tell.
  class Untold
    def files = raise(Change::Unknown, "git merge-base failed")
  end

  EVERY = Gate::STEPS.map(&:task)
  READ_CODE = %w[rubycritic steep rdoc:coverage conveyance].freeze
  READ_PART = %w[test:javascript test:doxygen test:tasks].freeze

  def test_a_change_to_documentation_leaves_out_what_reads_only_code
    assert_equal [*READ_PART, *READ_CODE], left("docs/reference/output.md")
  end

  def test_a_change_to_the_core_or_its_signatures_leaves_out_only_the_tests_that_are_apart
    assert_equal READ_PART, left("lib/conveyance/plan.rb")
    assert_equal READ_PART, left("sig/conveyance/plan.rbs")
  end

  def test_a_change_to_what_reads_javascript_runs_its_tests
    ["lib/conveyance/javascript.rb", "lib/conveyance/javascript/reader.mjs", "test/conveyance/javascript_test.rb", "test/typescript.rb"].each do |file|
      refute_includes left(file), "test:javascript", file
    end
  end

  def test_a_change_to_what_reads_doxygen_runs_its_tests
    ["lib/conveyance/doxygen.rb", "lib/conveyance/doxygen/reader.rb", "test/conveyance/doxygen_test.rb", "test/doxygen.rb", "tasks/test_area.rb", "tasks/move_check.rb", "tasks/doxygen_check.rb", "test/tasks/doxygen_check_test.rb"].each do |file|
      refute_includes left(file), "test:doxygen", file
    end
    assert_includes left("lib/conveyance/doxygen.rb"), "test:javascript"
    assert_includes left("lib/conveyance/javascript.rb"), "test:doxygen"
  end

  def test_a_change_to_a_task_its_test_or_what_the_tests_share_runs_the_tests_of_the_tasks
    ["tasks/ci_plan.rb", "test/tasks/ci_plan_test.rb", "test/test_helper.rb", "exe/conveyance", "fledge.kdl"].each do |file|
      refute_includes left(file), "test:tasks", file
    end
  end

  def test_a_change_to_a_workflow_runs_the_tests_that_read_the_workflows
    refute_includes left(".github/workflows/linux.yml"), "test:tasks"
  end

  def test_a_change_to_the_tests_of_lib_leaves_out_what_does_not_read_them
    assert_equal [*READ_PART, *READ_CODE], left("test/conveyance/plan_test.rb")
  end

  def test_a_change_to_what_every_check_runs_on_leaves_out_none
    %w[Gemfile.lock conveyance.gemspec mise.toml mise.linux.toml Rakefile tasks/quality.rake].each { |file| assert_empty left(file), file }
  end

  def test_one_file_among_others_is_enough
    assert_empty left("docs/README.md", "tasks/gate.rb", "lib/conveyance/javascript/reader.rb", "lib/conveyance/doxygen/reader.rb")
  end

  def test_runs_every_check_when_git_cannot_tell_what_changed_and_says_why
    gate = Gate.new(Untold.new)

    assert_equal EVERY, gate.chosen.map(&:task)
    assert_includes gate.report.join, "Every check ran, because git merge-base failed"
  end

  def test_runs_every_check_and_leaves_nothing_when_it_is_told_to
    gate = Gate.new(nil)

    assert_equal EVERY, gate.chosen.map(&:task)
    assert_empty gate.report
  end

  def test_says_what_it_left_why_and_how_to_run_it
    report = Gate.new(Changed.new(["lib/conveyance/plan.rb"])).report.join("\n")

    assert_includes report, "Left for CI, since your change touches nothing that they read: test:javascript, test:doxygen, test:tasks.\n  To run them now: bundle exec rake test:javascript test:doxygen test:tasks\n"
    assert_includes report, "bundle exec rake build build:check"
  end

  def test_the_gate_passes_only_when_every_check_did
    steps = [Gate::Step.new(task: "good", proof: /fine/), Gate::Step.new(task: "bad", proof: /fine/)]

    passed, words = run_gate(steps, "puts 'fine' if ARGV.last == 'good'")

    refute passed
    assert_equal "The gate failed: bad. To run one check alone: bundle exec rake bad", words.lines(chomp: true).last
    assert run_gate(steps, "puts 'fine'").first
  end

  def test_the_proof_of_alibi_needs_the_word_of_every_rule
    proof = Gate::STEPS.find { it.task == "alibi" }.proof
    rules = Dir[File.expand_path("../../.config/alibi/*.kdl", __dir__)].map { ".config/alibi/#{File.basename(it)}: passed: no matches" }

    assert_match proof, rules.join("\n")
    refute_match proof, rules.drop(1).join("\n")
    refute_match proof, rules[..-2].join("\n")
  end

  private def left(*files)
    gate = Gate.new(Changed.new(files))
    EVERY - gate.chosen.map(&:task)
  end

  private def run_gate(steps, program)
    passed = nil
    words, = capture_subprocess_io { passed = Gate.new(Changed.new([]), steps:, rake: [RbConfig.ruby, "--disable-gems", "-e", program, "--"]).pass? }
    [passed, words]
  end
end
