# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/checks"

class ChecksTest < Minitest::Test
  # A check that a Ruby program stands in for. Its last words are "done".
  def check(name, program)
    Check.new(name:, command: [RbConfig.ruby, "--disable-gems", "-e", "$stdout.sync = true; #{program}"], proof: /done/)
  end

  def test_a_check_that_fails_has_what_it_wrote_in_one_piece
    noisy = %w[a b].map { |name| check(name, "3.times { puts '#{name}'; warn '#{name}'; sleep 0.05 }; exit 3") }

    words, = run_checks(noisy)

    assert_match(/^== a: FAILED in [\d.]+ s, with exit status 3\n#{"a\n" * 6}/, words)
    assert_match(/^== b: FAILED in [\d.]+ s, with exit status 3\n#{"b\n" * 6}/, words)
  end

  def test_a_check_that_passes_has_one_line
    words, failed = run_checks([check("quiet", "puts 'much'; puts 'done'")])

    assert_match(/\A\n== quiet: passed in [\d.]+ s\n\z/, words)
    assert_empty failed
  end

  def test_runs_every_check_and_returns_those_that_failed_in_their_order
    checks = [check("one", "sleep 0.2; exit 1"), check("two", "puts 'done'"), check("three", "abort 'done'")]

    assert_equal %w[one three], run_checks(checks).last.map(&:name)
  end

  # Windows gives a process that Ruby's Process.kill("KILL") ends the exit status 0.
  def test_a_check_that_ends_early_with_the_status_of_success_fails
    words, failed = run_checks([check("cut", "puts 'half'; exit! 0; puts 'done'")])

    assert_equal ["cut"], failed.map(&:name)
    assert_match(%r{^== cut: FAILED in [\d.]+ s, since it ended without printing /done/\nhalf\n}, words)
  end

  def test_a_check_that_something_kills_fails
    _words, failed = run_checks([check("killed", "puts 'half'; Process.kill(:KILL, Process.pid); sleep; puts 'done'")])

    assert_equal ["killed"], failed.map(&:name)
  end

  def test_a_check_can_print_what_is_no_text
    words, failed = run_checks([check("bytes", %q($stdout.write("\xff done\n"); exit 1))])

    assert_equal ["bytes"], failed.map(&:name)
    assert_includes words, "\uFFFD done\n"
  end

  # What the checks wrote, and those that failed.
  private def run_checks(checks)
    failed = nil
    words, = capture_subprocess_io { failed = Checks.new(checks).failures }
    [words, failed]
  end
end
