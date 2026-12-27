# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"

class JavaScriptNameTest < Minitest::Test
  def names(*texts, within: nil) = Conveyance::JavaScript::Name.all(texts, file: "till.d.ts", within:)

  def test_what_something_has_is_in_it
    found = names("till.open", "till#open", "tills.open", "till").map { |name| name.in?(names("safe", "till")) }

    assert_equal [true, true, false, false], found
  end

  def test_a_name_can_do_without_its_class
    assert_equal names("till.open"), names("till.open", within: "Till").map(&:plain)
    refute_equal names("till.open"), names("till.open", within: "Till")
  end
end
