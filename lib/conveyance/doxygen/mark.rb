# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Mark < Data.define(:number)
      # No word of a project's is in what Doxygen reads as a comment, so none can be taken
      # for a mark.
      FOUND = /cvy[bd]\d+n\d+e/

      HALVES = %w[b d].freeze

      private_constant :FOUND, :HALVES

      def self.in(text) = text.scan(FOUND).flatten.map { |word| [new(number: word.to_s[4...-1].to_s), word.to_s[3].to_s] }

      def in_place_of(style) = "/**#{'<' if style.behind?} #{self} */"

      def to_s
        # Doxygen can lose the brief description, which is the first sentence, or the other
        # one alone. With commands for the two, Doxygen 1.18.0 often ends with a fault on a
        # Mac.
        HALVES.map { |half| "cvy#{half}#{number}e" }.join(". ")
      end
    end
  end
end
