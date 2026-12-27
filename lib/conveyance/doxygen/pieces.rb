# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Pieces
      def initialize
        @texts = []
      end

      def add(text)
        @texts << text
        @texts.size - 1
      end

      def replace(piece, text)
        @texts[piece] = text
      end

      def with(added) = @texts.map.with_index { |text, piece| "#{added[piece]}#{text}" }.join
    end
  end
end
