# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Balance
      def initialize(outer)
        @outer = outer
        @closing = []
      end

      def close(blocks, piece)
        @closing << piece if since(blocks).empty?
      end

      def even_out(here, copy)
        # Each branch can have the head of a function whose body is below them all.
        copy.replace(here.last.heads, ");")
        copy.replace(since(here.blocks), ";")
        copy.replace(@closing, " ")
      end

      private def since(blocks) = blocks.pieces_since(@outer)
    end
  end
end
