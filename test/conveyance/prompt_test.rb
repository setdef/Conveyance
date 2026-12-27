# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"

class PromptTest < Minitest::Test
  def question(text) = Conveyance::Question.new(text:, answers: { "y" => "yes", "n" => "no" })

  def setup
    @input, @typing = IO.pipe
    @input.define_singleton_method(:tty?) { true }
    @err = StringIO.new
    @err.define_singleton_method(:tty?) { true }
  end

  def teardown = [@input, @typing].each(&:close)

  # The time is long enough for a line that is there, and short enough that a
  # prompt that never gets one fails its test soon.
  def prompt(input: @input, err: @err, seconds: 5) = Conveyance::Prompt.new(input:, console: Conveyance::Console.new(out: StringIO.new, err:), seconds:)

  def ask(**) = prompt(**).ask(question("Move? [y/n]"))

  def type(text) = @typing.write(text)

  def test_gives_what_the_answer_stands_for
    type("y\n")

    assert_equal "yes", ask
    assert_equal "Move? [y/n] ", @err.string
  end

  def test_takes_an_answer_in_any_case_with_space_around_it
    type("  N \r\n")

    assert_equal "no", ask
  end

  def test_takes_one_line_for_each_question
    type("y\nn\n")
    asking = prompt

    assert_equal %w[yes no], %w[a b].map { |text| asking.ask(question(text)) }
  end

  def test_asks_again_after_a_line_that_is_no_answer
    type("\nmaybe\n\xFF\nn\n")

    assert_equal "no", ask
    assert_equal "Move? [y/n] " * 4, @err.string
  end

  def test_the_end_of_the_input_ends_the_wait
    type("maybe\n")
    @typing.close

    assert_nil ask
    assert_equal "Move? [y/n] Move? [y/n] \n", @err.string
    @typing = StringIO.new
  end

  def test_an_input_that_can_no_longer_be_read_gives_no_answer
    [Errno::EIO, IOError].each do |failure|
      broken = StringIO.new
      broken.define_singleton_method(:tty?) { true }
      broken.define_singleton_method(:gets) { raise failure }

      assert_nil ask(input: broken), failure.name
    end
  end

  def test_stops_waiting_after_its_time
    type("y")

    assert_nil ask(seconds: 0.05)
    assert_equal "Move? [y/n] \n", @err.string
  end

  def test_waits_two_minutes
    assert_equal 120, Conveyance::Prompt.new(input: @input, console: nil).seconds
  end

  def test_asks_only_when_the_input_and_standard_error_are_terminals
    type("y\n")
    plain = StringIO.new("y\n")
    redirected = StringIO.new

    assert_nil ask(input: plain)
    assert_nil ask(err: redirected)
    assert_empty @err.string
    assert_empty redirected.string
  end

  def test_nothing_is_asked_by_what_does_not_ask
    assert_nil Conveyance::NoPrompt.new.ask(question("Move?"))
  end
end
