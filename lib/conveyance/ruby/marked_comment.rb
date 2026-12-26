# frozen_string_literal: true

module Conveyance
  class Ruby
    class MarkedComment
      def self.of(comment) = ((comment.format == "markdown") ? MarkdownComment : self).new(comment)

      def initialize(comment)
        @comment = comment
      end

      def to_markdown = Markdown.from(BlockParser.new(format: @comment.format).parse(@comment.text))
    end
  end
end
