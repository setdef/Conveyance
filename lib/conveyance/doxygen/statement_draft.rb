# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StatementDraft
      def initialize(site, above: nil)
        @site = site
        @above = above
        @parts = CodeParts.new
      end

      def add(text) = @parts.add(text)

      def apart? = @parts.end_with?(":") && code.apart?

      def macro? = @parts.end_with?(")") && code.macro?

      def ended_by(span, type)
        start, whole = top(code, type)
        Statement.new(start, whole, Ending.new(place: span.place, before: span.before, text: span.text, after: span.after))
      end

      def top(whole, type)
        above = @above
        return [@site, whole] unless above && MacroLine.new(code: above.code).part_of?(whole, type)

        above.top(above.code.in_front_of(whole), type)
      end

      def code = @parts.code
    end
  end
end
