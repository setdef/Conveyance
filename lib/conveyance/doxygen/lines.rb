# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Lines
      # A comment that a tool takes for being about the next line.
      NEXT_LINE = %r{\A\s*/[/*].*(?:NOLINTNEXTLINE|cppcheck-suppress|coverity\[)}

      private_constant :NEXT_LINE

      def initialize(file, text)
        @file = file
        @lines = text.lines
        @starts = LineStarts.new(@lines)
      end

      def spot(offset)
        line = @starts.number(offset)
        Spot.new(place: Place.new(file: @file, line:), line: text(line), column: offset - @starts.of(line))
      end

      def site(offset)
        spot = spot(offset)
        place = spot.place
        line = place.line
        above = @lines.first(line - 1).reverse_each.take_while { |text| text.match?(NEXT_LINE) }
        Site.new(place:, top: line - above.size, before: spot.before)
      end

      def whole(number) = statement(text(number), @starts.of(number + 1))

      def statement(code, to)
        from = to - code.lstrip.bytesize
        above = Above.new(site: site(from))
        Statement.new(code: TightCode.of(code), above:, behind: Behind.new(above:, ending: spot(from + code.strip.bytesize)))
      end

      private def text(number) = @lines.fetch(number - 1)
    end
  end
end
