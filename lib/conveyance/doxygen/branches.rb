# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Branches
      def initialize
        @open = []
        @here = Juncture.top
      end

      def blank? = @open.any?(&:blank?)

      def parameters? = @here.nesting.inside?

      def braces = @here.nesting.braces

      def take(text, piece)
        @open.each { |conditional| conditional.close(@here, piece) } if text == "}"
        @here = @here.behind(text, piece)
      end

      def direct(directive, &)
        case directive.role
        when "open" then @open << Conditional.new(directive.condition, @here)
        when "turn" then @here = @open.last&.turn(directive.condition, @here, &) || @here
        when "close" then return @here = @open.pop&.end(@here) || @here
        end
        @here = @here.with(last: nil)
      end
    end
  end
end
