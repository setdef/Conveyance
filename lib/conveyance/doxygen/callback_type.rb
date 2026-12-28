# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CallbackType
      def initialize(copy)
        @copy = copy
        @word = ""
      end

      def take(text, piece)
        case text
        when ";", "{" then @start = nil
        # What is behind a word such as __attribute__ is about the type, and is no part of it.
        when "(" then found unless @word.start_with?("__")
        when /\w/
          @word = text[/\w+(?=\W*\z)/].to_s
          @start = [piece, text] if text.match?(/\btypedef\b/)
        end
      end

      private def found
        # Doxygen 1.18.0 takes a function with a callback of one type for one with a callback of
        # another, unless it doesn't know that they are types.
        @start&.then { |piece, text| @copy.replace([piece], text.sub(/\btypedef\b/, "extern")) }
        @start = nil
      end
    end
  end
end
