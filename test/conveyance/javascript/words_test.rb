# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/javascript"

class JavaScriptWordsTest < Minitest::Test
  def words(comment) = Conveyance::JavaScript::Words.in(comment).to_s

  def test_a_star_at_the_start_of_a_line_is_a_mark_with_or_without_a_space
    assert_equal "Totals.\n\nIn cents.", words("/**\n *Totals.\n *\n * In cents.\n */")
  end
end
