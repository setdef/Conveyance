# frozen_string_literal: true

module Conveyance
  class Ruby
    class MarkdownComment
      def initialize(comment)
        @comment = comment
      end

      def to_markdown = @comment.text
    end
  end
end
