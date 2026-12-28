# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Part < Data.define(:text)
      def code = text

      def to_s = text

      def sign = text.rstrip[-1]

      private def lines = "\n" * text.count("\n")
    end
  end
end
