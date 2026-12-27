# frozen_string_literal: true

require_relative "../test_helper"

class SiteTest < Minitest::Test
  PLACE = Conveyance::Place.new(file: "till.h", line: 4)

  def site(before, top: 4) = Conveyance::Site.new(place: PLACE, top:, before:)

  def test_puts_lines_above_the_directives_in_its_margin
    assert_equal Conveyance::Edit.new(place: PLACE.with(line: 3), count: 0, lines: ["  /* Pays.", "", "   */"]), site("  ", top: 3).addition(["/* Pays.", "", " */"])
  end

  def test_knows_code_in_front_from_a_margin
    assert_equal [false, true], ["\t ", "\tint a; "].map { |before| site(before).behind_code? }
  end
end
