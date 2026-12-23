# frozen_string_literal: true

require_relative "../test_helper"

class RewriteTest < Minitest::Test
  # The edits of a destination.
  Edits = Data.define(:additions, :removals, :copies)

  def edit(file, line, count, *lines) = Conveyance::Edit.new(place: Conveyance::Place.new(file:, line:), count:, lines:)

  def test_a_comment_and_its_declaration_can_share_a_file
    sources = Conveyance::Sources.new("shop.txt" => "declaration\ncomment\ncode\n")
    destination = Edits.new(additions: [edit("shop.txt", 1, 0, "documentation")], removals: [edit("shop.txt", 2, 1)], copies: [])

    assert_equal({ "shop.txt" => "documentation\ndeclaration\ncode\n" }, Conveyance::Rewrite.new(sources, [destination]).changes)
  end
end
