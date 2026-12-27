# frozen_string_literal: true

module Conveyance
  class JavaScript
    class ParameterFinding < Data.define(:name, :comment)
      OBJECTION = "has a comment of its own. Write it as a @param tag in the comment of the function"

      private_constant :OBJECTION

      def comments = []

      def explained = []

      def problems(_scope) = [comment.on(name).problem([OBJECTION])]
    end
  end
end
