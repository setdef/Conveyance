# frozen_string_literal: true

module Conveyance
  class Destination < Data.define(:declaration, :moves)
    def problems
      rivals = moves.reject { |move| move.comment.text == first_comment.text }
      rivals.map { |rival| rival.problem("its declaration at #{declaration.place} also gets the comment at #{first_comment.place}, which is different") }
    end

    def additions = declaration.text.empty? ? declaration.document(first_comment) : []

    def removals = moves.map { |move| move.comment.removal }

    def copies = declaration.undocument

    private def first_comment = moves.fetch(0).comment
  end
end
