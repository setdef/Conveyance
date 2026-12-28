# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DocComment < Data.define(:span, :words, :subject, :mark, :surroundings)
      def place = span.place

      def file = place.file

      def last_line = span.last_line

      def needed? = surroundings.shared? && !(subject && elsewhere?)

      def behind? = style.behind?

      def elsewhere? = surroundings.inside? || behind?

      def mark_in(copy, piece) = (subject || style).mark_in(copy, piece, mark)

      def named(name, homes) = span.comment(name:, text: words.to_s, homes:)

      private def style = CommentStyle.of(span.text)
    end
  end
end
