# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CommentLine
      def initialize(span)
        @span = span
        @style = CommentStyle.of(span.text)
      end

      def below?(comment)
        # A comment behind code is about something else.
        comment.style.goes_on_in?(@style) && @span.place.line == comment.last_line + 1 && @span.before.strip.empty?
      end

      def added_to(above) = above.with(text: "#{above.text}\n#{@span.before}#{@span.text}", after: @span.after)
    end
  end
end
