# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"

class DoxygenHomesTest < Minitest::Test
  def homes(path, *headers) = Conveyance::Doxygen::Homes.new(headers).of(path).headers

  def test_the_header_with_the_same_name_is_the_home
    assert_equal %w[include/till.h], homes("src/till.c", "include/order.h", "include/till.h")
  end

  def test_the_header_in_the_folders_most_like_its_own_is_the_home
    assert_equal %w[include/net/util.h], homes("src/net/util.c", "include/db/util.h", "include/net/util.h", "util.h")
    assert_equal %w[a/include/util.h], homes("a/src/util.c", "a/include/util.h", "b/include/util.h")
    assert_equal %w[Inc/can.h], homes("Src/can.c", "Inc/Legacy/can.h", "Inc/can.h")
    assert_equal %w[Inc/Legacy/can.h], homes("Src/Legacy/can.c", "Inc/Legacy/can.h", "Inc/can.h")
  end

  def test_only_whole_names_of_folders_count
    assert_equal %w[include/net/util.h], homes("src/net/util.c", "cents/util.h", "include/net/util.h")
  end

  def test_two_that_are_as_near_are_both_homes
    assert_equal %w[a/till.h b/till.h], homes("till.c", "a/till.h", "b/till.h")
  end

  def test_without_one_it_would_be_beside_the_file
    assert_equal %w[src/till.h], homes("src/till.c")
    assert_equal %w[src/till.hpp], homes("src/till.cpp", "include/order.hpp", "include/order.h")
  end
end
