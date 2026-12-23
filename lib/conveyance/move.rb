# frozen_string_literal: true

module Conveyance
  class Move < Data.define(:comment, :name, :declaration)
    def to_s = "#{comment.place}: #{name} -> #{declaration.place}"

    def objection
      "its declaration at #{declaration.place} has a different comment" unless declaration.text.empty? || started?
    end

    def rivalry(other)
      first = other.comment
      return if first.text == comment.text

      message = "#{name}: the comment at #{first.place} also belongs on its declaration at #{declaration.place}"
      Problem.new(place: comment.place, message:)
    end

    def edits
      return [comment.removal] if started?

      [*declaration.document(comment), comment.removal]
    end

    private def started? = declaration.text == comment.text
  end
end
