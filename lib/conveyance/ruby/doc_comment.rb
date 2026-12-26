# frozen_string_literal: true

module Conveyance
  class Ruby
    class DocComment < Data.define(:name, :comment, :block, :manner)
      def header? = block.header?

      def place = block.place

      def markings = block.parts.markings(comment)

      def problems = (manner.objections(block.text) + block.objections).map { |objection| to_comment.problem([objection]) }

      def to_comment = block.comment_on(name, block.carried(comment, manner))
    end
  end
end
