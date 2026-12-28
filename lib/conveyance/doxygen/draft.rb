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

      def last = stretch(@last)

      def statement(type)
        text = @text.byteslice(@part..).to_s
        code = text.byteslice((Opening.new(text).start(type))..).to_s
        stretch(@end - code.bytesize).statement(code)
      end

      def next = Draft.new(@lines, @end)

      private def stretch(from) = Stretch.new(lines: @lines, from:, to: @end)
    end
  end
end
