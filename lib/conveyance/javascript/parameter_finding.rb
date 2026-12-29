# frozen_string_literal: true

module Conveyance
  class JavaScript
    class ParameterFinding < Finding
      OBJECTION = "has a comment of its own. Write it as a @param tag in the comment of the function"

      private_constant :OBJECTION

      def problems(_scope) = [comment.problem(name, [OBJECTION])]
    end
  end
end
