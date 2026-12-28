# frozen_string_literal: true

module Conveyance
  class Doxygen
    class LineStarts
      def initialize(lines)
        # The last one is where the file ends.
        @starts = lines.each_with_object([0]) { |line, starts| starts << (starts.fetch(-1) + line.bytesize) }
      end

      def number(offset) = @starts.bsearch_index { |start| start > offset } || (@starts.size - 1)

      def of(number) = @starts.fetch(number - 1)
    end
  end
end
