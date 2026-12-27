# frozen_string_literal: true

require_relative "../../test_helper"
require "conveyance/ruby/tools"

class InlineTypesTest < Minitest::Test
  def types(comment) = Conveyance::Ruby::InlineTypes.new(comment:)

  def test_has_every_line_of_each_type
    comment = "  # Pays.\n  # @rbs sum: Integer -- the sum\n  #\n  #   in cents\n  # Then more.\n  #: (Integer) -> void\n"

    assert_equal ["@rbs sum: Integer -- the sum\n  #\n  #   in cents", ": (Integer) -> void"], types(comment).to_a
  end

  def test_has_a_type_that_rbs_cannot_parse
    assert_equal ["@rbs sum: ((("], types("# @rbs sum: (((\n").to_a
  end

  def test_has_nothing_in_a_comment_without_types
    ["", "# Pays.\n", "=begin\n@rbs sum: Integer\n=end\n"].each { |comment| assert_empty types(comment).to_a }
  end

  def test_is_the_same_when_only_the_rest_of_the_comment_differs
    assert types("# Pays.\n#: () -> void\n").same?(types("#--\n#: () -> void\n"))
    refute types("#: () -> void\n").same?(types("#: () -> Integer\n"))
  end
end
