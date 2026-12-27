# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Declaration < Data.define(:site, :names, :comments, :foreign)
      def place = site.place

      def text = comments.join("\n")

      def entry(implemented) = Entry.new(place:, text: [*implemented, text].reject(&:empty?).join("\n"))

      def properties = names.group_by(&:property).values

      def document(comment) = [site.addition(comment.lines)]

      def undocument = comments.map { |comment| comment.span.removal }

      def objections
        # Above the line, a comment would be about the first thing on it.
        return [] if comments.any? || !site.behind_code?

        [["is declared behind other code at ", place, ". Start a line with its declaration"]]
      end
    end
  end
end
