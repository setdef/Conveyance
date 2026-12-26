# frozen_string_literal: true

module Conveyance
  class Ruby
    class MarkedText < Data.define(:text, :format)
      # A fence that RDoc doesn't read is here too, so that a table in it stays in it.
      FENCE = /(?<fence>`{3,}|~{3,})[^`\n]*\n(?:.*\n)*? *\k<fence> *$/

      TABLE = /\|.*\n *\|[ :|-]+(?:\n *\|.*)+/

      BLOCK = /#{BlockSource::LEAD}(?:#{FENCE}|#{TABLE})/

      private_constant :FENCE, :TABLE, :BLOCK

      def mark(numbers)
        text.gsub(BLOCK).with_index { |found, number| numbers.include?(number) ? FoundBlock.new(number:, text: found, format:).to_s : found }
      end
    end
  end
end
