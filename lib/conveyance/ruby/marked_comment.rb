# frozen_string_literal: true

module Conveyance
  class Ruby
    class MarkedComment
      def self.of(comment) = ((comment.format == "markdown") ? MarkdownComment : self).new(comment)

      def initialize(comment)
        @comment = comment
      end

      def to_markdown = Markdown.from(document)

      def to_document = document.tap { |document| Container.all_in(document.parts).each(&:fill) }

      private def document = BlockParser.new(format: @comment.format).parse(@comment.text)
    end
  end
end
