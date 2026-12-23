# frozen_string_literal: true

require_relative "../test_helper"

class EntryTest < Minitest::Test
  def entry(text, line) = Conveyance::Entry.new(place: Conveyance::Place.new(file: "lib/a.rb", line:), text:)

  def test_two_entries_for_a_name_say_what_both_say_at_the_place_of_the_first
    assert_equal entry("a\nb", 1), entry("a", 1) + entry("b", 2)
    assert_equal entry("b", 1), entry("", 1) + entry("b", 2)
    assert_equal entry("a", 1), entry("a", 1) + entry("", 2)
  end
end
