# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Lines
      # A comment that a tool takes for being about the next line.
      NEXT_LINE = %r{\A\s*/[/*].*(?:NOLINTNEXTLINE|cppcheck-suppress|coverity\[)}

      private_constant :NEXT_LINE

      def initialize(text)
        @lines = ["", *text.lines]
        @statements = {}
      end

      def site(span)
        place = span.place
        top = place.line
        top -= 1 while @lines.fetch(top - 1).match?(NEXT_LINE)
        Site.new(place:, top:, before: span.before)
      end

      def statement(place) = @statements[place] ||= whole(place, @lines.fetch(place.line))

      private def whole(place, code)
        text = code.lstrip
        ending = Ending.new(place:, before: code.delete_suffix(text), text:, after: "")
        Statement.new(site(ending), TightCode.of(code), ending)
      end
    end
  end
end
