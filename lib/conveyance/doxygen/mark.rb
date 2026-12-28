# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Mark < Data.define(:number)
      # What Doxygen reads as a comment has no word of a project's but the name of what the comment
      # is about, which isn't in the documentation, so none can be taken for a mark.
      FOUND = /cvy([a-zA-Z])(\d+n\d+)e/

      private_constant :FOUND

      def self.in(text) = text.scan(FOUND).map { |half, number| [new(number: number.to_s), half.to_s] }

      def to_s = halves(%w[b d])

      def halves(names)
        # Doxygen can lose the brief description, which is the first sentence, or the other
        # one alone. With commands for the two, Doxygen 1.18.0 often ends with a fault on a
        # Mac.
        names.map { |half| "cvy#{half}#{number}e" }.join(". ")
      end
    end
  end
end
