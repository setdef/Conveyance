# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/doxygen"

class DoxygenNestingTest < Minitest::Test
  def test_no_statement_has_started_at_the_top_of_a_file
    refute_predicate Conveyance::Doxygen::Nesting.top, :partial?
  end
end
