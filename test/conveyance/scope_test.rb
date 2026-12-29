# frozen_string_literal: true

require_relative "../test_helper"

class ScopeTest < Minitest::Test
  # What becomes of a comment, as far as a scope reads it.
  Decided = Data.define(:name, :place, :declared) do
    def within?(selection) = selection.include?(declared)
  end

  def decided(name, line, declared) = Decided.new(name:, place: Conveyance::Place.new(file: "till.c", line:), declared:)

  def names(*decisions) = Conveyance::Scope.new(["till.h"], decisions).decisions.map(&:name)

  def test_two_comments_that_start_on_one_line_are_in_a_run_together
    assert_equal %w[pay give], names(decided("pay", 2, "till.h"), decided("give", 2, "bank.h"), decided("count", 3, "bank.h"))
  end
end
