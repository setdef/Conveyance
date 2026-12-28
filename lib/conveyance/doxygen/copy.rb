# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Copy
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

      def line(piece) = @pieces.first(piece).sum(1) { |text| text.count("\n") }

      def to_s = @pieces.join
    end
  end
end
