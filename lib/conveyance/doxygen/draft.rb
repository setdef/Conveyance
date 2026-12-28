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

      def statement(type) = @lines.statement(Opening.new(@text.byteslice(@part..).to_s).code(type), @end)

      def next = Draft.new(@lines, @end)
    end
  end
end
