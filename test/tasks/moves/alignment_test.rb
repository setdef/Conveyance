# frozen_string_literal: true

require_relative "../../test_helper"
require_relative "../../../tasks/moves/alignment"

class MovesAlignmentTest < Minitest::Test
  BEFORE = "# Sells.\n# Buys.\nclass Till\n\n  # Pays.\n  def pay = 1\nend\n"

  def left(after, before = BEFORE, heights = { 1 => 2, 5 => 1 }) = Moves::Alignment.new(before, after).left(heights)

  def test_finds_what_came_in_above_each_line
    after = "module Shop\n  # Pays.\n  #\n  def pay: () -> void\nend\n"

    assert_equal({ 2 => ["  # Pays.\n", "  #\n"] }, Moves::Alignment.new("module Shop\n  def pay: () -> void\nend\n", after).added)
  end

  def test_finds_what_is_left_of_each_comment
    assert_equal({ 1 => [], 5 => [] }, left("class Till\n\n  def pay = 1\nend\n"))
    assert_equal({ 1 => ["#--\n"], 5 => ["  #--\n", "  # rubocop:enable all\n"] }, left("#--\nclass Till\n\n  #--\n  # rubocop:enable all\n  def pay = 1\nend\n"))
    assert_equal({ 1 => ["# Two.\n"] }, left("# Two.\n", "# One.\n# Two.\n", { 1 => 2 }))
    assert_equal({ 1 => [] }, left("\uFEFFx = 1\n", "\uFEFF# One.\nx = 1\n", { 1 => 1 }))
  end

  def test_fails_when_another_line_changed
    ["class Till\n\n  def pay = 2\nend\n", "class Till\n  def pay = 1\nend\n", "class Till\n\n  def pay = 1\nend\nx\n"].each do |after|
      assert_raises(Moves::Alignment::Broken) { left(after) }
    end
    assert_raises(Moves::Alignment::Broken) { left("y = 1\nz = 1\n", "x = 1\n# One.\nz = 1\n", { 2 => 1 }) }
    assert_raises(Moves::Alignment::Broken) { Moves::Alignment.new("a\nb\n", "a\n").added }
  end
end
