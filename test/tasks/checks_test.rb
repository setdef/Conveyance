# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/checks"

class ChecksTest < Minitest::Test
  # Stands in for rake, and does what the task that it is given says.
  PROGRAM = [RbConfig.ruby, "--disable-gems", "-e", "$stdout.sync = true; eval(ARGV.first)"].freeze

  def test_prints_what_each_check_writes_in_one_piece
    noisy = %w[a b].map { "3.times { puts '#{it}'; warn '#{it}'; sleep 0.05 }" }

    words, = run_checks(at_once: noisy)

    assert_includes words, "a\n" * 6
    assert_includes words, "b\n" * 6
  end

  def test_runs_every_check_and_names_each_that_failed
    words, failed = run_checks(first: "puts 'one'; exit 1", at_once: ["puts 'two'; exit 2", "puts 'three'", "abort 'four'"])

    %w[one two three four].each { |word| assert_includes words.lines(chomp: true), word }
    assert_equal ["puts 'one'; exit 1", "puts 'two'; exit 2", "abort 'four'"], failed
  end

  def test_the_first_check_ends_before_the_others_start
    words, = run_checks(first: "sleep 0.2; puts 'one'", at_once: ["puts 'two'"])

    assert_operator words.index("one"), :<, words.index("two")
  end

  # What the checks wrote, and those that failed.
  private def run_checks(first: "", at_once: [])
    failed = nil
    words, = capture_subprocess_io { failed = Checks.new(PROGRAM).failures(first:, at_once:) }
    [words, failed]
  end
end
