# frozen_string_literal: true

require_relative "../test_helper"

class PlaceTest < Minitest::Test
  def place(file, line) = Conveyance::Place.new(file:, line:)

  def test_places_sort_by_file_and_then_by_line
    assert_operator place("lib/a.rb", 9), :<, place("lib/a.rb", 10)
    assert_operator place("lib/a.rb", 10), :<, place("lib/b.rb", 9)
  end

  def test_shows_a_place_from_another_folder
    assert_equal "gems/shop/lib/a.rb:1", place("lib/a.rb", 1).from("gems/shop").to_s
    assert_equal "../../lib/a.rb:1", place("lib/a.rb", 1).from("../..").to_s
    assert_equal "lib/a.rb:1", place("lib/a.rb", 1).from(".").to_s
  end
end
