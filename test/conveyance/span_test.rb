# frozen_string_literal: true

require_relative "../test_helper"

class SpanTest < Minitest::Test
  PLACE = Conveyance::Place.new(file: "till.c", line: 4)

  def span(before, text, after = "") = Conveyance::Span.new(place: PLACE, before:, text:, after:)

  def test_its_lines_lose_the_margin_of_the_first
    assert_equal ["/* Pays.", " *   Now.", "*/"], span("\t  ", "/* Pays.\n\t   *   Now.\n */").lines
    assert_equal ["/* Pays.", " */"], span("int a; ", "/* Pays.\n */").lines
  end

  def test_takes_the_lines_that_have_nothing_else
    assert_equal Conveyance::Edit.new(place: PLACE, count: 2, lines: []), span("  ", "/* Pays.\n */", " ").removal
  end

  def test_leaves_the_code_around_it
    assert_equal ["  int a;", "  int b;"], span("  int a; ", "/* Pays. */", " int b;").removal.lines
    assert_equal ["  int b;"], span("  ", "/* Pays. */", " int b;").removal.lines
  end
end
