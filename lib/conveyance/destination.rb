# frozen_string_literal: true

module Conveyance
  class Destination < Data.define(:declaration, :moves)
    def problems = moves.reject { |move| move.comment.text == text }.map { |move| move.problem(conflict) }

    def additions = documented? ? [] : declaration.document(first_comment)

    def removals = moves.map { |move| move.comment.removal }

    def copies = declaration.undocument

    # The declaration takes one text: the one it has, or the first to come.
    private def text = documented? ? declaration.text : first_comment.text

    private def conflict
      place = "its declaration at #{declaration.place}"
      documented? ? "#{place} has a different comment" : "#{place} also gets the comment at #{first_comment.place}, which is different"
    end

    private def documented? = !declaration.text.empty?

    private def first_comment = moves.fetch(0).comment
  end
end
