# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StatementDraft
      def initialize(site, above: nil)
        @site = site
        @above = above
        @parts = []
        @word = false
      end

      def add(text)
        # Two words need something between them.
        @parts << ((@word && text.match?(/\A\w/)) ? " #{text}" : text)
        @word = text.match?(/\w\z/)
      end

      def apart?
        # A label ends with a colon, and a macro is one word. A table can have a hundred
        # thousand parts, too many to put together after each.
        (@parts.one? || @parts.last == ":") && code.apart?
      end

      def macro? = (@parts.one? || @parts.last == ")") && code.macro?

      def ended_by(span, type)
        start, whole = top(code, type)
        Statement.new(start, whole, Ending.new(place: span.place, before: span.before, text: span.text, after: span.after))
      end

      def top(whole, type)
        above = @above
        return [@site, whole] unless above && MacroLine.new(code: above.code).part_of?(whole, type)

        above.top(above.code.in_front_of(whole), type)
      end

      def code = TightCode.new(text: @parts.join)
    end
  end
end
