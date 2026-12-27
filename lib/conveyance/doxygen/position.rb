# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Position
      attr_reader :line

      def initialize(text)
        @text = text
        @line = 1
        @start = 0
        @offset = 0
      end

      def before = @text.byteslice(@start...@offset).to_s

      def pass(part)
        lines = part.count("\n")
        @line += lines
        @start = @offset + part.byterindex("\n").to_i + 1 if lines.positive?
        @offset += part.bytesize
      end
    end
  end
end
