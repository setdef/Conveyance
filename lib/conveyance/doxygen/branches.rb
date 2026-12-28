# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Branches
      attr_reader :here

      def initialize(copy)
        @copy = copy
        @open = []
        @here = Nesting.top
      end

      def blocks = @here.blocks

      def inside? = @here.inside?

      def off? = @open.any?(&:off?)

      def blank? = @open.any?(&:blank?)

      def read(part) = blank? ? Gap.new(text: part.text) : part

      def behind(sign)
        @open.each { |conditional| conditional.close(blocks, sign.piece) } if sign.closes?
        @here = sign.opens? ? @here.into(yield, sign) : @here.behind(sign)
      end

      def take(directive)
        condition = directive.condition
        case directive.role
        when "open"
          @open << Conditional.new(condition, @here)
          start(@here)
        when "turn" then @open.last&.then { |innermost| start(innermost.turn(condition, @here, @copy)) }
        when "close" then @open.pop&.then { |innermost| @here = innermost.end(@here) }
        end
      end

      # Nothing is in front of the first code of a branch.
      private def start(here)
        @here = here.with(last: nil)
      end
    end
  end
end
