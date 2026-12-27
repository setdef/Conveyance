# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Finding
      attr_reader :aim, :to_comment

      def initialize(comment, homes, aim)
        @aim = aim
        @to_comment = MovableComment.new(comment:, homes:).on(aim.name)
        @judgment = Judgment.new(comment, aim, homes)
      end

      def placed? = !@aim.obstacle

      def problems(declarations) = @judgment.objections(declarations).map { |objection| @to_comment.problem(objection) }
    end
  end
end
