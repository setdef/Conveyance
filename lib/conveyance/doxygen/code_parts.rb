# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CodeParts
      def initialize
        @parts = []
        @word = false
      end

      def add(text)
        # Two words need something between them.
        @parts << ((@word && text.match?(/\A\w/)) ? " #{text}" : text)
        @word = text.match?(/\w\z/)
      end

      def end_with?(sign)
        # A table can have a hundred thousand parts, too many to put together after each.
        @parts.one? || @parts.last == sign
      end

      def code = TightCode.new(text: @parts.join)
    end
  end
end
