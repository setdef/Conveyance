# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Position
      def initialize(text)
        @text = text
        @offset = 0
        @line = 1
        @counted = 0
      end

      def line
        # Few parts of a text need to know, so the lines are counted when one does.
        @line += @text.byteslice(@counted, @offset - @counted).to_s.count("\n")
        @counted = @offset
        @line
      end

      def before = @text.byteslice(((@text.byterindex("\n", @offset) || -1) + 1)...@offset).to_s

      def pass(part)
        @offset += part.bytesize
      end
    end
  end
end
