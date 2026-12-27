# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Judgment
      def initialize(comment, aim, homes)
        @comment = comment
        @obstacle = aim.obstacle
        @statements = aim.nearest(homes)
      end

      def objections(declarations)
        obstacle = @obstacle
        return [obstacle.message] if obstacle

        Objections.new(comment: @comment).to_a + declarations.at(@statements).flat_map { |declaration| declaration.objections(@comment) }
      end
    end
  end
end
