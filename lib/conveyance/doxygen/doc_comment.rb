# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DocComment < Data.define(:span, :words, :mark, :surroundings)
      def place = span.place

      def file = place.file

      def last_line = span.last_line

      def needed? = surroundings.shared?

      def behind? = style.behind?

      def elsewhere? = surroundings.inside? || behind?

      def in_copy = mark.in_place_of(style)

      def named(name, homes) = span.comment(name:, text: words.to_s, homes:)

      private def style = CommentStyle.of(span.text)
    end
  end
end
