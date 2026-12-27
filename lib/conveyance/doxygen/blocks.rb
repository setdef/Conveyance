# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Blocks
      def initialize(header)
        @header = header
        @heading = Heading.new(words: [])
        @own = {}
      end

      def take(text, piece)
        return @heading = @heading.behind(text) unless %w[; { }].include?(text)

        @own[piece] = !@heading.shared?(@header) if text == "{"
        @heading = Heading.new(words: [])
      end

      def own?(braces) = braces.any? { |piece| @own[piece] }
    end
  end
end
