# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Directives
      def initialize(code, waiting)
        @code = code
        @branches = code.branches
        @waiting = waiting
      end

      def take(directive)
        meet(directive)
        @branches.take(directive)
        @code.add(@branches.read(directive))
        @code.split unless @branches.inside?
      end

      private def meet(directive)
        return @waiting.include_follows if directive.include_line?

        # A comment above a macro is on that, whatever code comes after it.
        macro = directive.macro
        @waiting.code_follows(macro) if macro && !@branches.blank?
      end
    end
  end
end
