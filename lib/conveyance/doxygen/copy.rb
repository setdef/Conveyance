# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Copy
      # Ends a call, and with the brace the head of a function too, which Doxygen takes one for.
      # Where neither is open, Doxygen would lose a comment right behind the brace, but not behind
      # the last sign.
      END_OF_CALL = ";{};"

      # A piece with code, or with a comment that is on the code in front of it.
      CODE = %r{\A\s*(?:/\*\*<|[^\s\#/])}

      private_constant :END_OF_CALL, :CODE

      def initialize
        @pieces = []
      end

      def add(text)
        @pieces << text
        @pieces.size - 1
      end

      def replace(pieces, text) = pieces.each { |piece| @pieces[piece] = text }

      def mark(piece, words)
        @pieces[piece] = "#{words}#{@pieces.fetch(piece)}"
      end

      def end_call
        last = @pieces.rindex { |piece| piece.match?(CODE) }.to_i
        @pieces[last] = "#{@pieces[last]}#{END_OF_CALL}"
      end

      def line(piece) = @pieces.first(piece).sum(1) { |text| text.count("\n") }

      def to_s = @pieces.join
    end
  end
end
