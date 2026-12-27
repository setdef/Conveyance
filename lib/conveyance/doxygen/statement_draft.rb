# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StatementDraft
      def initialize(site)
        @site = site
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
        (@parts.one? || @parts.last == ":") && tight_code.apart?
      end

      def ended_by(span) = Statement.new(@site, tight_code, Ending.new(place: span.place, before: span.before, text: span.text, after: span.after))

      private def tight_code = TightCode.new(text: @parts.join)
    end
  end
end
