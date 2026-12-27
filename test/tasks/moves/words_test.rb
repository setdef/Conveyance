# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/intended"
require_relative "../../../tasks/moves/words"

class MovesWordsTest < Minitest::Test
  def missing(before, after) = Moves::Words.new(before).missing_in(Moves::Words.new(after))

  def test_finds_each_word_that_is_missing_or_there_less_often
    assert_equal %w[E], missing("R. E. Tarjan", "1. R. Tarjan")
    assert_equal %w[pay], missing("pay, pay", "pay")
    assert_empty missing("+pay+ *now*", "**now**, `pay`")
  end

  def test_a_word_that_markup_divides_is_still_there
    assert_empty missing("w1[https://example.com]", "w[1](https://example.com)")
  end

  def test_leaves_out_what_a_conversion_does_on_purpose
    assert_equal %w[pay], Moves::Intended.kept_words(":call-seq:\n  <b>pay</b>", tomdoc: false).split
    assert_equal %w[Public: Pays.], Moves::Intended.kept_words("Public: Pays.", tomdoc: false).split
    assert_equal %w[Pays.], Moves::Intended.kept_words("Public: Pays.", tomdoc: true).split
  end
end
