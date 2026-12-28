# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Declaration < Data.define(:statement, :names, :comments)
      def place = statement.place

      def text = comments.map { |comment| comment.words.to_s }.join("\n")

      def document(comment)
        lines = comment.lines
        [statement.room(lines).addition(lines)]
      end

      def undocument = comments.map { |comment| comment.span.removal }

      def objections(comment) = comments.empty? ? statement.room(comment.span.lines).objections : []
    end
  end
end
