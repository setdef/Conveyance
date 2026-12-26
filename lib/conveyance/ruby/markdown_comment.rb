# frozen_string_literal: true

module Conveyance
  class Ruby
    class MarkdownComment
      def initialize(comment)
        @comment = comment
      end

      def to_markdown = @comment.text

      def to_document = @comment.parse
    end
  end
end
