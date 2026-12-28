# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MarkPair < Data.define(:mark)
      SAID = %w[B D].freeze

      BELOW = %w[P P].freeze

      private_constant :SAID, :BELOW

      def self.agreeing(found)
        below = found.filter_map { |mark, half| mark if BELOW.include?(half) }
        found.reject { |mark, half| BELOW.include?(half) || (SAID.include?(half) && !below.include?(mark)) }
      end

      def said = mark.halves(SAID)

      def below = mark.halves(BELOW)
    end
  end
end
