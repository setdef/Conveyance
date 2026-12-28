# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Conditional
      attr_reader :around

      def initialize(condition, outer, around)
        @outer = outer
        @around = around
        @blank = condition.never?
        @alone = condition.always? || outer.inside?
        @balance = Balance.new(outer.blocks)
      end

      def blank? = @blank || @around.blank?

      def close(blocks, piece)
        @balance.close(blocks, piece)
        @around.close(blocks, piece)
      end

      def turn(condition, here, copy)
        @alone ||= !@blank && here.partial?
        @blank = @alone || condition.never?
        return here if @alone

        # The code goes on at the depth that the last branch leaves it at, so the braces of
        # those before it can't count.
        @balance.even_out(here, copy)
        @outer
      end

      def end(here) = here.last.none? ? here.with(last: @outer.last) : here
    end
  end
end
