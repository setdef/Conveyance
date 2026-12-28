# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Stretch < Data.define(:lines, :from, :to)
      def span(text)
        start = lines.spot(from)
        Span.new(place: start.place, before: start.before, text:, after: ending.after)
      end

      def statement(code)
        above = Above.new(site: lines.site(from))
        Statement.new(code: TightCode.of(code), above:, behind: Behind.new(above:, ending:))
      end

      private def ending = lines.spot(to)
    end
  end
end
