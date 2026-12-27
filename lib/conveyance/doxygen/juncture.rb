# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Juncture < Data.define(:nesting, :last, :piece)
      # What whole statements end with. Nothing is one, too.
      WHOLE = [nil, ";", "{", "}", ",", ":", ")"].freeze

      private_constant :WHOLE

      def self.top = new(nesting: Nesting.none, last: nil, piece: 0)

      def behind(text, piece) = with(nesting: nesting.take(text, piece), last: text, piece:)

      def partial? = nesting.inside? || !WHOLE.include?(last)

      def heads = (last == ")") ? [piece] : []

      def opened_since(other) = nesting.opened_since(other.nesting)
    end
  end
end
