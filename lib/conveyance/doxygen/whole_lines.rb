# frozen_string_literal: true

module Conveyance
  class Doxygen
    class WholeLines
      def initialize(lines)
        @lines = lines
        @found = {}
      end

      def statement(number)
        # A macro can declare several names, and its line is one declaration for them all.
        @found.fetch(number) { @found[number] = @lines.whole(number) }
      end
    end
  end
end
