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
        @waiting.include_follows if directive.include_line?
        @branches.take(directive)
        @code.add(@branches.read(directive))
        @code.draft.split unless @branches.inside?
      end
    end
  end
end
