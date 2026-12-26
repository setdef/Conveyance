# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsWritten
      def misreading(_comments) = ""

      def objections(_comment) = []

      def without_files(text)
        # RDoc takes a directive with a backslash before it for text.
        text.gsub(HiddenLines::INCLUDE) { |mark| "#{mark}\\" }
      end

      def unprinted = ToolSection::ALL

      def carry(parts, _comment) = RbsComment.of(parts.moving)

      def seen(subject, texts) = subject.comments.map { |comment| texts.words(comment) }.join
    end
  end
end
