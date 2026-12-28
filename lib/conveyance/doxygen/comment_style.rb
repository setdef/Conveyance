# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CommentStyle < Data.define(:start)
      # A row of slashes is a part of what starts below it. With a title behind it on its
      # line, Doxygen doesn't read it.
      DOXYGEN = %r{\A(?:/\*{3,}/|/{4,}[^\S\n]*\n\s*)?\K(?:/\*\*(?![*/])|/\*!|///(?!/)|//!)<?}

      private_constant :DOXYGEN

      def self.of(comment) = new(start: comment[DOXYGEN].to_s)

      def doxygen? = !start.empty?

      def behind? = start.end_with?("<")

      def mark_in(copy, piece, mark) = copy.mark(piece, "/**#{'<' if behind?} #{mark} */")
    end
  end
end
