# frozen_string_literal: true

module Conveyance
  class Destination < Data.define(:declaration, :moves)
    def problems = moves.filter_map { |move| chosen.refusal(move) }

    def additions = declaration.text.empty? ? declaration.document(chosen.comment) : []

    def removals = moves.map { |move| move.comment.removal }

    def copies = declaration.undocument

    private def chosen = moves.fetch(0)
  end
end
