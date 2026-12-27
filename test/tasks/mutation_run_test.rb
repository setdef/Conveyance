# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../../tasks/mutation_run"
require "json"
require "tmpdir"

class MutationRunTest < Minitest::Test
  # Stands in for pym: writes the log that it is given, if any, and exits with
  # the status it is given.
  PYM = [RbConfig.ruby, "--disable-gems", "-rfileutils", "-e", <<~RUBY].freeze
    status, log = ARGV
    if log
      FileUtils.mkdir_p("reports/mutation")
      File.write("reports/mutation/mutation.json", log)
    end
    exit Integer(status)
  RUBY

  OUT_OF_TIME = "Your poka-yokes ran past this red rabbit's time limit of 7474 ms, and none of them had failed."
  KILLED = "The red rabbit test's process was ended by signal KILL after 3 of the red rabbit's 9 controls finished, while PriceTest#test_price ran."

  def setup = @root = Dir.mktmpdir

  def teardown = FileUtils.remove_entry(@root)

  def test_passes_when_every_red_rabbit_has_an_answer
    passed, words = run_pym(0, rabbit("Killed", "Expected: 1"), rabbit("Ignored", "equivalent"))

    assert passed
    assert_empty words
  end

  def test_fails_as_pym_does
    refute run_pym(1, rabbit("Survived")).first
  end

  def test_fails_when_pym_ends_without_a_log
    refute run_pym(2).first
  end

  # The log could be one that an earlier run left.
  def test_never_takes_the_log_of_an_earlier_run_for_an_answer
    run_pym(0, rabbit("Killed"))

    passed, words = run_pym(0)

    refute passed
    assert_includes words, "pym didn't write reports/mutation/mutation.json"
  end

  def test_a_red_rabbit_whose_tests_ran_out_of_time_has_no_answer
    passed, words = run_pym(0, rabbit("Killed"), rabbit("Timeout", OUT_OF_TIME, line: 9))

    refute passed
    assert_includes words, "lib/price.rb:9:6 EqualityOperator: a > b\n  #{OUT_OF_TIME}\n"
    refute_includes words, "lib/price.rb:1:"
  end

  def test_every_red_rabbit_without_an_answer_is_named_when_others_are_missed_too
    _passed, words = run_pym(1, rabbit("Survived"), rabbit("Timeout", OUT_OF_TIME, line: 2), rabbit("RuntimeError", KILLED, line: 3))

    assert_includes words, "lib/price.rb:2:6"
    assert_includes words, "lib/price.rb:3:6"
  end

  def test_a_red_rabbit_that_stops_the_project_from_loading_is_detected
    ["NameError: uninitialized constant Price::Tax", "LoadError: cannot load such file -- tax\nlib/price.rb:1"].each do |reason|
      assert run_pym(0, rabbit("RuntimeError", reason, done: 0)).first, reason
    end
  end

  def test_a_red_rabbit_whose_tests_something_else_ended_has_no_answer
    [
      KILLED,
      "The red rabbit test's process exited with status 1 after 0 of the red rabbit's 9 controls finished.",
      "The red rabbit test's process didn't start a poka-yoke within 300 seconds, so pym can't tell whether a control rejects the red rabbit.",
      "SystemExit: exit",
      "Errno::ENOMEM: Cannot allocate memory - fork(2)",
    ].each { |reason| refute run_pym(0, rabbit("RuntimeError", reason, done: 0)).first, reason }
  end

  def test_an_error_after_the_project_loaded_is_no_answer
    refute run_pym(0, rabbit("RuntimeError", "NameError: uninitialized constant Price::Tax", done: 1)).first
  end

  # pym would take a stored Timeout for an answer in the next run.
  def test_the_next_run_reuses_no_result_when_one_is_missing
    store = write_stored_results

    run_pym(0, rabbit("Timeout", OUT_OF_TIME))

    refute_path_exists store
  end

  def test_the_next_run_can_reuse_the_results_when_none_is_missing
    store = write_stored_results

    run_pym(1, rabbit("Survived"))

    assert_path_exists store
  end

  def test_a_pass_on_another_system_than_linux_says_that_the_weekly_run_has_the_last_word
    %w[arm64-darwin25 x64-mingw-ucrt].each do |platform|
      _passed, words = run_pym(0, rabbit("Killed"), platform:)

      assert_includes words, "The weekly run has the last word"
    end
  end

  def test_a_failure_on_another_system_than_linux_says_nothing_of_the_weekly_run
    refute_includes run_pym(1, rabbit("Survived"), platform: "arm64-darwin25").last, "weekly"
  end

  # Whether the run passed, and what was printed.
  private def run_pym(status, *rabbits, platform: "x86_64-linux")
    log = JSON.generate("files" => { "lib/price.rb" => { "mutants" => rabbits } }) unless rabbits.empty?
    passed = nil
    words, = capture_subprocess_io { passed = MutationRun.new(@root, platform:).pass?({}, *PYM, status.to_s, *log) }
    [passed, words]
  end

  private def rabbit(status, reason = nil, line: 1, done: 3)
    place = { "start" => { "line" => line, "column" => 6 }, "end" => { "line" => line, "column" => 12 } }
    { "status" => status, "statusReason" => reason, "mutatorName" => "EqualityOperator", "replacement" => "a > b", "location" => place, "testsCompleted" => done }
  end

  private def write_stored_results
    File.join(@root, "reports/pym-incremental.json").tap do |path|
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, "{}")
    end
  end
end
