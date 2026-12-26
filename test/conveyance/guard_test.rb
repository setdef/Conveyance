# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"

class GuardTest < Minitest::Test
  # Stands for Signal and for Process, and remembers what was asked of them.
  class System
    attr_reader :asked

    def initialize
      @asked = []
    end

    def trap(number, handler) = @asked << [:trap, number, handler]

    def kill(number, pid) = @asked << [:kill, number, pid]

    def exit!(status) = @asked << [:exit!, status]

    def pid = 42
  end

  def setup
    @err = StringIO.new
    @system = System.new
  end

  def guard(windows: false)
    console = Conveyance::Console.new(out: StringIO.new, err: @err)
    Conveyance::Guard.new(console, windows:, signals: @system, processes: @system)
  end

  def test_leaves_without_waiting_for_a_thread_that_still_reads
    guard.leave(2)

    assert_equal [[:exit!, 2]], @system.asked
  end

  def test_returns_what_the_run_returns
    assert_equal 1, guard.run { 1 }
    assert_empty @err.string
  end

  def test_ends_the_program_by_the_signal
    number = Signal.list["TERM"]

    assert_equal 128 + number, guard.run { raise SignalException, "TERM" }
    assert_equal [[:trap, number, "SYSTEM_DEFAULT"], [:kill, number, 42]], @system.asked
    assert_equal "conveyance: stopping\n", @err.string
  end

  def test_exits_with_the_signals_status_on_windows
    assert_equal 130, guard(windows: true).run { raise Interrupt }
    assert_empty @system.asked
  end

  def test_says_that_running_again_finishes_a_move
    guard(windows: true).run { raise Conveyance::Unfinished, Signal.list["INT"] }

    assert_equal "conveyance: stopping. Running the same command again finishes the move\n", @err.string
  end

  def test_answers_a_fault_with_its_trace_the_version_and_where_to_report_it
    status = guard.run { raise NoMethodError, "undefined" }
    lines = @err.string.lines(chomp: true)

    assert_equal 2, status
    assert_match(/guard_test\.rb:\d+/, lines.first)
    assert_equal ["conveyance: a fault in Conveyance: NoMethodError: undefined", "conveyance #{Conveyance::VERSION}", RUBY_DESCRIPTION, "conveyance: report it at https://forum.setdef.com/c/conveyance"], lines.last(4)
  end

  def test_a_fault_that_is_no_standard_error_exits_with_2
    [LoadError, NoMemoryError, SystemStackError].each do |fault|
      assert_equal 2, guard.run { raise fault }, fault.name
    end
  end
end
