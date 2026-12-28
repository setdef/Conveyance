# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CallbackType
      # What is behind a word such as __attribute__ is about the type, and is no part of it.
      ATTRIBUTE = /__\w+\s*\z/

      private_constant :ATTRIBUTE

      def initialize(copy)
        @copy = copy
        @names = []
      end

      def take(text, piece)
        case text
        when "typedef" then @names = [piece]
        when ";", "{" then @names = []
        when "(" then found unless @attribute
        else @attribute = text.match?(ATTRIBUTE)
        end
      end

      private def found
        # Without the word, the name is one of a variable. Doxygen 1.18.0 takes a function with a
        # callback of one type for one with a callback of another, unless it doesn't know that
        # they are types.
        @copy.replace(@names, "")
        @names = []
      end
    end
  end
end
