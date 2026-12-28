# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Nesting < Data.define(:outer, :blocks, :parentheses, :last)
      def self.top = new(outer: nil, blocks: Blocks.new(open: []), parentheses: Parentheses.none, last: nil)

      def behind(sign) = (sign.closes? ? outer || Nesting.top : with(parentheses: parentheses.behind(sign.text))).with(last: sign)

      def into(block, sign)
        # A parameter can have braces, as in `till a = {}`, and what is in them is in the
        # parentheses too.
        with(outer: self, blocks: blocks.into(block), last: sign)
      end

      def own? = blocks.own?

      def inside? = parentheses.any?

      def partial? = inside? || !(last.nil? || last.whole?)
    end
  end
end
