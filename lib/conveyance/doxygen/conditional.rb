# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Conditional
      attr_reader :around

      def initialize(condition, outer, around)
        @outer = outer
        @around = around
        @choice = Choice.new(condition, inside: outer.inside?)
        @balance = Balance.new(outer.blocks)
      end

      def off? = @choice.off? || @around.off?

      def blank? = @choice.left_out? || @around.blank?

      def close(blocks, piece)
        @balance.close(blocks, piece)
        @around.close(blocks, piece)
      end

      def turn(condition, here, copy)
        @choice.turn(condition, partial: here.partial?)
        return here if @choice.one?

        # The code goes on at the depth that the last branch leaves it at, so the braces of
        # those before it can't count.
        @balance.even_out(here, copy)
        @outer
      end

      def end(here) = here.last.none? ? here.with(last: @outer.last) : here
    end
  end
end
