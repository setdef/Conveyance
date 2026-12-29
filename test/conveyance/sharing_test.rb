# frozen_string_literal: true

require_relative "../test_helper"

class SharingTest < Minitest::Test
  def entry(line) = Conveyance::Entry.new(place: Conveyance::Place.new(file: "sig/till.rbs", line:), text: "")

  def claim(name) = Conveyance::Claim.new(name:, comment: Conveyance::Comment.new(place: Conveyance::Place.new(file: "lib/till.rb", line: 1), names: [name], explained: [], notice: "", text: "", lines: [], homes: [""], removal: nil, revealed: ""))

  def problem(name, before) = Conveyance::Sharing.new({ "pay" => claim("pay"), "set total" => claim("set total") }, before).problem(name)&.to_s

  def test_names_the_comment_that_moves_onto_the_declaration_of_another_name
    before = { "pay" => entry(2), "refund" => entry(2) }

    assert_equal "lib/till.rb:1: pay is declared at sig/till.rbs:2, which declares refund too, so refund would get its comment. Declare the two apart, or give them the same comment.", problem("refund", before)
  end

  def test_has_nothing_to_say_about_a_name_that_shares_no_declaration
    before = { "pay" => entry(2), "refund" => entry(3) }

    assert_nil problem("refund", before)
    assert_nil problem("pay", before)
    assert_nil problem("close", before)
  end
end
