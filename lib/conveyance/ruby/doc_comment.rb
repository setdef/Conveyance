# frozen_string_literal: true

module Conveyance
  class Ruby
    class DocComment < Data.define(:names, :comment, :block, :manner, :homes)
      def header? = block.header?

      def problems = names.product(block.objections).map { |name, objection| Problem.about(name, block.place, [objection]) }

      def to_comment = block.comment_on(names, block.carried(comment, manner), homes)
    end
  end
end
