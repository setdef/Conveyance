# frozen_string_literal: true

module Conveyance
  class Ruby
    class CommentBlock < Data.define(:above, :parts, :below, :snippet)
      def text = parts.text

      def header?
        # RDoc takes the notice at the top of a file for the documentation of
        # whatever comes first.
        below.strip.empty? && text.match?(Directives::COPYRIGHT)
      end

      def objections = Objections.new(parts, staying).to_a

      def removal(place) = Edit.new(place:, count: parts.height, lines: staying)

      private def staying = StayingLines.new(parts, above).to_a
    end
  end
end
