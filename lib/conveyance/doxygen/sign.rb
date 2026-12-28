# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Sign < Data.define(:text, :piece)
      # What whole statements end with. Nothing is one, too.
      WHOLE = ["", ";", "{", "}", ",", ":", ")"].freeze

      private_constant :WHOLE

      def self.none = new(text: "", piece: 0)

      def none? = text.empty?

      def opens? = text == "{"

      def closes? = text == "}"

      def end? = text == ";" || opens? || closes?

      def whole? = WHOLE.include?(text)

      def heads = (text == ")") ? [piece] : []
    end
  end
end
