# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"

class ProgressTest < Minitest::Test
  # A delay that ends when the test says, rather than after a time.
  class Held
    def run(late)
      @late = late
      yield
    end

    def end_now = @late.call
  end

  def setup
    @err = StringIO.new
    @err.define_singleton_method(:tty?) { true }
    @held = Held.new
  end

  def progress(shown: true) = Conveyance::Progress.new(console: Conveyance::Console.new(out: StringIO.new, err: @err), delay: @held, shown:)

  def test_says_what_it_is_doing_once_it_has_taken_long
    progress.watch do |progress|
      progress.doing("working out the moves")
      assert_empty @err.string
      @held.end_now
      progress.doing("writing the files")
    end

    assert_equal "conveyance: working out the moves\nconveyance: writing the files\n", @err.string
  end

  def test_says_that_it_reads_the_project_before_any_other_step
    progress.watch { @held.end_now }

    assert_equal "conveyance: reading the project\n", @err.string
  end

  def test_says_nothing_when_it_is_not_to_be_shown
    progress(shown: false).watch { @held.end_now }

    assert_empty @err.string
  end

  def test_says_nothing_to_what_is_not_a_terminal
    @err = StringIO.new
    progress.watch { @held.end_now }

    assert_empty @err.string
  end

  def test_gives_what_the_block_gives
    assert_equal(:status, progress.watch { :status })
  end

  def test_a_delay_calls_once_its_time_is_over
    called = Thread::Queue.new

    Conveyance::Delay.new(seconds: 0).run(-> { called.push(:late) }) { assert_equal :late, called.pop(timeout: 5) }
  end

  def test_a_delay_ends_only_once_the_call_it_made_has
    begun = Thread::Queue.new
    finished = false
    late = -> do
      begun.push(:late)
      sleep 0.1
      finished = true
    end

    Conveyance::Delay.new(seconds: 0).run(late) { begun.pop(timeout: 5) }

    assert finished
  end

  def test_a_delay_that_is_not_over_calls_nothing_and_does_not_wait
    calls = []
    threads = Thread.list
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    result = Conveyance::Delay.new(seconds: 60).run(-> { calls << :late }) { :done }

    assert_equal [:done, []], [result, calls]
    assert_empty Thread.list - threads
    assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - started, :<, 30
  end
end
