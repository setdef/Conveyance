# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Sign < Data.define(:text, :piece)
      # What whole statements end with.
      WHOLE = [";", "{", "}", ",", ":", ")"].freeze

      private_constant :WHOLE

      def opens? = text == "{"

      def closes? = text == "}"

      def end? = text == ";" || opens? || closes?

      def whole? = WHOLE.include?(text)

      def end_head(copy)
        copy.replace([piece], ");") if text == ")"
      end
    end
  end
end
