# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Parentheses < Data.define(:open)
      # A parenthesis that nothing closes is about its statement alone.
      CHANGES = { "(" => 1, ")" => -1, ";" => -Float::INFINITY }.freeze

      private_constant :CHANGES

      def self.none = new(open: 0)

      def behind(sign) = CHANGES.key?(sign) ? with(open: [open + CHANGES.fetch(sign), 0].max) : self

      def any? = open.positive?
    end
  end
end
