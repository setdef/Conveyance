# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Switch < Data.define(:words)
      # What Doxygen takes for the two, in any case.
      ON = %w[yes true 1 all].freeze
      OFF = %w[no false 0 none].freeze

      private_constant :ON, :OFF

      def on? = ON.include?(word)

      def off? = OFF.include?(word)

      private def word = words.join.downcase
    end
  end
end
