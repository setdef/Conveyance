# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"

class ParagraphTest < Minitest::Test
  def markdown(text, mark: "", margin: "") = Conveyance::Ruby::Paragraph.new(text:).to_markdown(Conveyance::Ruby::Indent.new(mark:, margin:))

  def test_each_line_has_a_newline = assert_equal("a\nb\nc\n", markdown("a\vb\nc"))

  def test_the_lines_are_indented_as_far_as_the_mark
    assert_equal "- a\n  b\n", markdown("a\vb", mark: "- ", margin: "    ")
    assert_equal "a\n:   b\n    c\n", markdown("b\vc", mark: "a\n:   ")
  end

  def test_a_line_below_a_joint_has_the_margin
    assert_equal "- \u7532\n    \u4e59\n", markdown("\u7532\0\u4e59", mark: "- ", margin: "    ")
  end

  def test_joins_the_lines_of_rdocs_markup_and_of_tomdoc
    assert_equal "a\vb\0c", Conveyance::Ruby::LineEnds.join(["a ", "b", "c"])
    assert_equal "a\vb", Conveyance::Ruby::LineEnds.join(["a", " ", "b"])
  end

  def test_a_line_that_would_underline_the_one_above_it_starts_with_an_entity
    assert_equal "==\n&#61;==\n&#61;\n=b\nb=\n", markdown("==\v===\v=\v=b\vb=")
  end

  def test_a_first_line_is_escaped_only_where_it_would_start_a_block
    { "# a" => "\\# a", "###### a" => "\\###### a", "#a" => "#a", "####### a" => "####### a", "12.a" => "12.a" }.each { |line, escaped| assert_equal "#{escaped}\n", markdown(line) }
    assert_equal "12\\. a\n12\\. b\n", markdown("12. a\v12. b")
  end
end
