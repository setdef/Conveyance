# frozen_string_literal: true

require_relative "../test_helper"

class EditsTest < Minitest::Test
  def edit(file, line, count, *lines) = Conveyance::Edit.new(place: Conveyance::Place.new(file:, line:), count:, lines:)

  def test_finds_where_a_line_was_before
    edits = Conveyance::Edits.new([edit("a.txt", 5, 2, "hidden"), edit("a.txt", 2, 2), edit("a.txt", 2, 2), edit("b.txt", 1, 1)])
    sources = Conveyance::Sources.new("a.txt" => "1\n2\n3\n4\n5\n6\n7\n", "b.txt" => "1\n2\n").revise(edits)

    assert_equal "1\n4\nhidden\n7\n", sources["a.txt"]
    assert_equal(["a.txt:1", "a.txt:4", "a.txt:7"], [1, 2, 4].map { |line| edits.place_before(Conveyance::Place.new(file: "a.txt", line:)).to_s })
    assert_equal "c.txt:3", edits.place_before(Conveyance::Place.new(file: "c.txt", line: 3)).to_s
  end
end
