# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Draft
      def initialize(lines, start)
        @lines = lines
        @last = @end = start
        @text = +""
        @below = +""
      end

      def add(part)
        text = part.code
        @text << text
        @below << text
        @last = @end
        @end += text.bytesize
      end

      def split
        @below = +""
      end

      def blank? = !@text.match?(/\S/)

      def heading = TightCode.of(@text).text

      def last = Stretch.new(lines: @lines, from: @last, to: @end)

      def statement(type) = @lines.statement(Opening.new(part).code(type), @end).with(type:)

      def open_call = OpenCall.new(text: @text)

      def next = Draft.new(@lines, @end)

      # A call above a directive is a statement when no other code follows.
      private def part = @below.match?(/\S/) ? @below : @text
    end
  end
end
