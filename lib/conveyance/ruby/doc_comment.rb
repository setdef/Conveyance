# frozen_string_literal: true

module Conveyance
  class Ruby
    class DocComment < Data.define(:name, :comment, :block, :manner, :homes)
      def header? = block.header?

      def problems = block.objections.map { |objection| to_comment.problem([objection]) }

      def to_comment = block.comment_on(name, block.carried(comment, manner), homes)
    end
  end
end
