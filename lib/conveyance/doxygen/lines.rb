# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Lines
      # A comment that a tool takes for being about the next line.
      NEXT_LINE = %r{^[ \t]*(?://|/\*).*(?:NOLINTNEXTLINE|cppcheck-suppress|coverity\[)}

      private_constant :NEXT_LINE

      def initialize(text)
        @lines = ["", *text.lines(chomp: true)]
        @statements = {}
      end

      def site(place, before)
        top = place.line
        top -= 1 while @lines.fetch(top - 1).match?(NEXT_LINE)
        Site.new(place:, top:, before:)
      end

      def statement(place) = @statements[place] ||= whole(place, @lines.fetch(place.line))

      private def whole(place, code)
        text = code.lstrip
        before = code.delete_suffix(text)
        Statement.new(site(place, before), TightCode.of(code), Ending.new(place:, before:, text:, after: ""))
      end
    end
  end
end
