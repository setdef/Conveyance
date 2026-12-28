# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Draft
      def initialize(lines, start)
        @lines = lines
        @last = @end = start
        @text = +""
        @part = 0
      end

      def add(part)
        text = part.code
        @text << text
        @last = @end
        @end += text.bytesize
      end

      def split
        @part = @text.bytesize
      end

      def heading = TightCode.of(@text).text

      def last = Stretch.new(lines: @lines, from: @last, to: @end)

      def statement(type) = @lines.statement(Opening.new(part).code(type), @end)

      def open_call = OpenCall.new(text: @text)

      def next = Draft.new(@lines, @end)

      # A call above a directive is a statement when no other code follows.
      private def part
        below = @text.byteslice(@part..).to_s
        below.match?(/\S/) ? below : @text
      end
    end
  end
end
