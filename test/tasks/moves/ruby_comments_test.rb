# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/ruby_comments"

class MovesRubyCommentsTest < Minitest::Test
  RUBY = "# Sells.\n#   Buys.\nclass Till\n=begin\nPays.\n\n---\n=end\n  def pay = 1 # Now.\nend\n"

  def height(line) = Moves::RubyComments.height(RUBY.lines, line - 1)

  def test_finds_where_a_comment_ends
    assert_equal [2, 1, 5, 1], [1, 2, 4, 9].map { |line| height(line) }
  end

  def test_reads_what_a_comment_says
    lines = RUBY.lines

    assert_equal [" Sells.\n", "   Buys.\n"], Moves::RubyComments.said(lines[0, 2])
    assert_equal [" Pays.\n", "\n", "---\n"], Moves::RubyComments.said(lines[3, 5])
    assert_equal [" Now.\n"], Moves::RubyComments.said(lines[8, 1])
    assert_empty Moves::RubyComments.said([])
  end

  def test_takes_comments_out
    assert_equal "class Till\n  def pay = 1 \nend\n", Moves::RubyComments.without_comments(RUBY, [1, 4, 9])
  end

  def test_tells_whether_a_line_can_declare_a_name
    { "Till#pay=" => "attr_writer pay: Integer", "Till.new" => "def initialize: () -> void", "Shop::Till" => "class Till", "Till#[]" => "def []: () -> void" }.each do |name, line|
      assert Moves::RubyComments.declares?(line, name), name
      refute Moves::RubyComments.declares?("def refund: () -> void", name), name
    end
  end
end
