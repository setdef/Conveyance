# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CommentStyle < Data.define(:start)
      DOXYGEN = %r{\A(?:/\*{3,}/|/{4,}\s*)?\K(?:/\*\*(?![*/])|/\*!|///(?!/)|//!)<?}

      private_constant :DOXYGEN

      def self.of(comment) = new(start: comment[DOXYGEN].to_s)

      def doxygen? = !start.empty?

      def goes_on_in?(other)
        # A block comment is whole.
        start.start_with?("//") && other == self
      end

      def behind? = start.end_with?("<")
    end
  end
end
