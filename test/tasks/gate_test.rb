# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/gate"

class GateTest < Minitest::Test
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

  private def run_gate(steps, program)
    passed = nil
    words, = capture_subprocess_io { passed = Gate.new(steps:, rake: [RbConfig.ruby, "--disable-gems", "-e", program, "--"]).pass? }
    [passed, words]
  end
end
