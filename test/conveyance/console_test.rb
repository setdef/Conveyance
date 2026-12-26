# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"

class ConsoleTest < Minitest::Test
  # A stream whose reader has gone.
  class Closed < StringIO
    def write(_text) = raise(Errno::EPIPE)
  end

  def setup
    @out = StringIO.new
    @err = StringIO.new
    @console = Conveyance::Console.new(out: @out, err: @err)
  end

  def test_prints_a_control_character_as_an_escape_on_both_streams
    @console.line("lib/a\n\e[31m\u009B.rb")
    @console.say("lib/é\t.rb")

    assert_equal "lib/a\\n\\e[31m\\u009B.rb\n", @out.string
    assert_equal "lib/é\\t.rb\n", @err.string
  end

  def test_a_question_ends_in_a_space_and_waits_for_the_answer
    @console.prompt("Move? [y/n]")

    assert_equal ["", "Move? [y/n] "], [@out.string, @err.string]
  end

  def test_asks_standard_error_whether_it_is_a_terminal
    assert_equal false, @console.tty?
  end

  def test_prints_a_name_that_is_not_utf_8
    @console.line("a\xFF.rb")

    assert_equal "a\uFFFD.rb\n", @out.string
  end

  def test_prints_a_page_as_it_is
    @console.page("one\ntwo\n")

    assert_equal "one\ntwo\n", @out.string
  end

  def test_a_reader_that_stopped_is_not_an_error
    console = Conveyance::Console.new(out: Closed.new, err: Closed.new)

    assert_nil console.line("a")
    assert_nil console.say("b")
  end

  # A stream that remembers whether it was told to write at once; StringIO
  # always does.
  class Buffered < StringIO
    attr_accessor :sync
  end

  def test_writes_each_line_at_once
    out = Buffered.new
    err = Buffered.new
    Conveyance::Console.new(out:, err:)

    assert_equal [true, true], [out.sync, err.sync]
  end
end
