# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Span < Data.define(:place, :before, :text, :after)
      def self.from(file, facts)
        facts => { line:, before:, text:, after: }
        new(place: Place.new(file:, line:), before:, text:, after:)
      end

      def lines = text.gsub(/\n[ \t]{0,#{margin.size}}/, "\n").split("\n")

      def removal = Edit.new(place:, count: text.lines.size, lines: [before, margin + after.lstrip].grep(/\S/))

      private def margin = before[/[ \t]*/].to_s
    end
  end
end
