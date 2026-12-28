# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Branches
      attr_reader :here

      def initialize(copy)
        @copy = copy
        @innermost = WholeFile.new
        @here = Nesting.top
      end

      def off? = @innermost.off?

      def blank? = @innermost.blank?

      def read(part) = blank? ? Gap.new(text: part.text) : part

      def behind(sign)
        @innermost.close(@here.blocks, sign.piece) if sign.closes?
        @here = sign.opens? ? @here.into(yield, sign) : @here.behind(sign)
      end

      def take(directive)
        condition = directive.condition
        case directive.role
        when "open"
          @innermost = Conditional.new(condition, @here, @innermost)
          start(@here)
        when "turn" then start(@innermost.turn(condition, @here, @copy))
        when "close"
          @here = @innermost.end(@here)
          @innermost = @innermost.around
        end
      end

      # Nothing is in front of the first code of a branch.
      private def start(here)
        @here = here.with(last: Sign.none)
      end
    end
  end
end
