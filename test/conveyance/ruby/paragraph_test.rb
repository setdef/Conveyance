# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby"

class ParagraphTest < Minitest::Test
  def lines(text, width) = Conveyance::Ruby::Paragraph.new(text:, width:).lines

  def test_the_lines_have_no_newlines
    assert_equal ["a b", "c  ", "d"], lines("a b c  \nd", 3)
    assert_empty lines("", 3)
  end
end
