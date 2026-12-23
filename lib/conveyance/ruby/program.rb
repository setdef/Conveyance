# frozen_string_literal: true

module Conveyance
  class Ruby
    class Program < Data.define(:text)
      def same?(other)
        ours = parsed
        theirs = other.parsed
        # Prism puts what most magic comments do into the tree, and === leaves out
        # where in the file each part is.
        ours.encoding == theirs.encoding && ours.value === theirs.value
      end

      def error = parsed.errors.first

      def parsed = ::Prism.parse(text)
    end
  end
end
