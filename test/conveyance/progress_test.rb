# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"

class ProgressTest < Minitest::Test
  def setup
    @err = StringIO.new
    @err.define_singleton_method(:tty?) { true }
  end

  def progress(shown: true) = Conveyance::Progress.new(console: Conveyance::Console.new(out: StringIO.new, err: @err), shown:)

  def test_says_each_step_as_it_starts
    progress.doing("reading the project")

    assert_equal "conveyance: reading the project\n", @err.string
  end

  def test_says_nothing_when_it_is_not_to_be_shown
    progress(shown: false).doing("reading the project")

    assert_empty @err.string
  end

  def test_says_nothing_to_what_is_not_a_terminal
    @err = StringIO.new
    progress.doing("reading the project")

    assert_empty @err.string
  end
end
