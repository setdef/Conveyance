# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Declaration < Data.define(:place, :names, :before, :comments)
      def text = comments.map(&:words).join("\n")

      def document(comment) = [Edit.new(place:, count: 0, lines: comment.lines.join("\n").gsub(/^(?=.)/, before).split("\n"))]

      def undocument = comments.map { |comment| comment.span.removal }

      def objections
        # Above the line, a comment would be about the first thing on it.
        return [] if comments.any? || !before.match?(/\S/)

        [["is declared behind other code at ", place, ". Start a line with its declaration"]]
      end
    end
  end
end
