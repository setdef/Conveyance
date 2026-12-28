# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DocComment < Data.define(:span, :words, :mark, :nesting, :sections, :unread)
      def place = span.place

      def file = place.file

      def last_line = place.line + span.text.count("\n")

      def in_copy = mark.in_place_of(CommentStyle.of(span.text))

      def named(name, homes) = Comment.new(place:, name:, notice: "", text: words.to_s, lines: span.lines, homes:, removal: span.removal, revealed: "")
    end
  end
end
