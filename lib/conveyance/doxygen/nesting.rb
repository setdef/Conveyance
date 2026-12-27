# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Nesting < Data.define(:outer, :braces, :parentheses)
      # What ends a statement, unless it is in parentheses.
      ENDS = %w[; { }].freeze

      private_constant :ENDS

      def self.none = new(outer: nil, braces: [], parentheses: Parentheses.none)

      def take(sign, piece)
        case sign
        # A parameter can have braces, as in `till a = {}`, and what is in them is in the
        # parentheses too.
        when "{" then with(outer: self, braces: [*braces, piece])
        when "}" then outer || Nesting.none
        when "(", ")", ";" then with(parentheses: parentheses.behind(sign))
        else self
        end
      end

      def inside? = parentheses.any?

      def whole?(sign) = ENDS.include?(sign) && !inside?

      def opened_since(other) = braces - other.braces
    end
  end
end
