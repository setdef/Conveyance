# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Declaration < Data.define(:statement, :names, :comments)
      def place = statement.place

      def text = comments.map { |comment| comment.words.to_s }.join("\n")

      def document(comment) = [statement.addition(comment.lines)]

      def undocument = comments.map { |comment| comment.span.removal }

      def objections(comment) = comments.empty? ? statement.objections(comment) : []
    end
  end
end
