# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Conditional
      def initialize(condition, outer)
        @outer = outer
        @blank = condition.never?
        @alone = condition.always? || outer.nesting.inside?
        @closing = []
      end

      def blank? = @blank

      def close(here, piece)
        @closing << piece if here.opened_since(@outer).empty?
      end

      def turn(condition, here, &)
        # The code goes on at the depth that the last branch leaves it at, so the braces of
        # those before it can't count.
        @alone ||= !@blank && here.partial?
        @blank = @alone || condition.never?
        return here if @alone

        # Each branch can have the head of a function whose body is below them all.
        { ");" => here.heads, ";" => here.opened_since(@outer), " " => @closing }.each { |text, pieces| pieces.each { |piece| yield piece, text } }
        @closing = []
        @outer
      end

      def end(here) = here.last ? here : here.with(last: @outer.last)
    end
  end
end
