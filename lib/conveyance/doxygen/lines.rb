# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Lines
      def initialize(file, text)
        @file = file
        @lines = text.lines
        @comments = NextLineComments.new(lines: @lines)
        @starts = LineStarts.new(@lines)
      end

      def spot(offset)
        line = @starts.number(offset)
        Spot.new(place: Place.new(file: @file, line:), line: text(line), column: offset - @starts.of(line))
      end

      def site(offset)
        spot = spot(offset)
        place = spot.place
        Site.new(place:, top: @comments.top(place.line), before: spot.before)
      end

      def whole(number) = statement(text(number), @starts.of(number + 1))

      def statement(code, to)
        from = to - code.lstrip.bytesize
        above = Above.new(site: site(from))
        Statement.new(code: TightCode.of(code), above:, behind: Behind.new(above:, ending: spot(from + code.strip.bytesize)), type: nil)
      end

      private def text(number) = @lines.fetch(number - 1)
    end
  end
end
