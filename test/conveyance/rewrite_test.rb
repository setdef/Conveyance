# frozen_string_literal: true

require_relative "../test_helper"

class RewriteTest < Minitest::Test
  # A move, and a landing on a declaration, as far as a rewrite reads them.
  Moved = Data.define(:comment, :landings)
  Landed = Data.define(:claim, :declaration)
  Claimed = Data.define(:comment)
  Commented = Data.define(:removal)

  # A declaration without a comment, which `addition` gives one.
  Declared = Data.define(:addition) do
    def text = ""

    def document(_comment) = [addition]

    def undocument = []
  end

  def edit(file, line, count, *lines) = Conveyance::Edit.new(place: Conveyance::Place.new(file:, line:), count:, lines:)

  def test_a_comment_and_its_declaration_can_share_a_file
    sources = Conveyance::Sources.new("shop.txt" => "declaration\ncomment\ncode\n")
    comment = Commented.new(removal: edit("shop.txt", 2, 1))
    declaration = Declared.new(addition: edit("shop.txt", 1, 0, "documentation"))
    move = Moved.new(comment:, landings: [Landed.new(claim: Claimed.new(comment:), declaration:)])

    assert_equal ["documentation\ndeclaration\ncode\n"], Conveyance::Rewrite.new(sources, Conveyance::Moves.new([move])).changes.map(&:after)
  end
end
