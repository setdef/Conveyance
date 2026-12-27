# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"

class RubyTextTest < Minitest::Test
  def assert_comment(comment, text, line) = assert_equal(comment, Conveyance::Ruby::RubyText.new("lib/a.rb", text).block_at(line).text)

  def test_a_comment_is_every_line_in_a_row_that_starts_with_a_hash
    assert_comment "  # Pays.\n\t#\n  #   till\n", "# No.\n\n  # Pays.\n\t#\n  #   till\n  def pay = 1 # No.\n", 3
    assert_comment "# Pays.\n", "# Pays.\n\n# No.\n", 1
    assert_comment "# Pays.", "a = 1\n# Pays.", 2
  end

  def test_a_block_comment_goes_to_its_end
    assert_comment "=begin rdoc\nPays.\n\n# =end\n=end now\n", "=begin rdoc\nPays.\n\n# =end\n=end now\n# No.\n=begin\n=end\n", 1
    assert_comment "=begin\n=end", "=begin\n=end", 1
  end
end
