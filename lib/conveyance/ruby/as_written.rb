# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsWritten
      def objections(_comment) = []

      def unprinted = ToolSection::ALL

      def carry(parts, _comment) = RbsComment.of(parts.moving)

      def seen(subject, texts) = subject.comments.map { |comment| texts.words(comment, self) }.join
    end
  end
end
