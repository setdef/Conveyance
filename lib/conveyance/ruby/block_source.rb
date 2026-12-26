# frozen_string_literal: true

module Conveyance
  class Ruby
    class BlockSource < Data.define(:text)
      LEAD = /^ *(?:(?:[*-]|\d+\.|[A-Za-z]\.) +)?/

      def lead = text[LEAD].to_s

      def to_s = text.gsub(/^#{margin}/, "").delete_prefix(lead)

      def whole? = !text.match?(/\n(?!#{margin}| *$)/)

      private def margin = " " * lead.size
    end
  end
end
