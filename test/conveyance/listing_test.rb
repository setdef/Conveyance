# frozen_string_literal: true

require_relative "../test_helper"
require "stringio"

class ListingTest < Minitest::Test
  # A declaration, as far as a listing reads one.
  Declared = Data.define(:place)

  def move(name, line)
    place = Conveyance::Place.new(file: "lib/a.rb", line:)
    comment = Conveyance::Comment.new(place:, names: [name], explained: [], notice: "", text: "", lines: [], homes: [""], removal: Conveyance::Edit.new(place:, count: 1, lines: []), revealed: "")
    landing = Conveyance::Landing.new(claim: Conveyance::Claim.new(comment:, name:), declaration: Declared.new(place: Conveyance::Place.new(file: "sig/a.rbs", line: 1)))
    Conveyance::Move.new(comment:, landings: [landing])
  end

  def test_lists_moves_by_place_and_those_at_one_place_in_the_order_given
    out = StringIO.new
    Conveyance::Listing.new(console: Conveyance::Console.new(out:, err: StringIO.new), from: ".").moves([move("c", 9), move("b", 3), move("a", 3)])

    assert_equal ["lib/a.rb:3: b -> sig/a.rbs:1", "lib/a.rb:3: a -> sig/a.rbs:1", "lib/a.rb:9: c -> sig/a.rbs:1"], out.string.lines(chomp: true)
  end
end
