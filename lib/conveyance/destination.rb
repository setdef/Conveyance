# frozen_string_literal: true

module Conveyance
  class Destination < Data.define(:declaration, :moves)
    def problems
      others = moves.reject { |move| move.comment.text == accepted.text }
      others.map { |move| move.problem("its declaration at #{declaration.place} has another comment, from #{accepted.place}") }
    end

    def additions = documented? ? [] : declaration.document(moves.fetch(0).comment)

    # The declaration takes one text: the one it has, or the first to come.
    private def accepted = documented? ? declaration : moves.fetch(0).comment

    private def documented? = !declaration.text.empty?
  end
end
