# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CallbackType
      def initialize(pieces)
        @pieces = pieces
      end

      def take(text, piece)
        case text
        when "typedef" then @start = piece
        when ";", "{" then @start = nil
        # What is behind a word such as __attribute__ is about the type, and is no part of it.
        when "(" then found unless @word.to_s.start_with?("__")
        when /\w/ then @word = text
        end
      end

      private def found
        # Doxygen 1.18.0 takes a function with a callback of one type for one with a callback of
        # another, unless it doesn't know that they are types.
        start = @start
        @pieces.replace(start, "extern") if start
        @start = nil
      end
    end
  end
end
