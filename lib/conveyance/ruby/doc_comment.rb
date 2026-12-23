# frozen_string_literal: true

module Conveyance
  class Ruby
    class DocComment
      def initialize(name, comment, texts)
        @name = name
        @comment = comment
        @place = Place.new(file: comment.location.relative_name, line: comment.line)
        @block = texts.fetch(@place.file).block_at(@place.line)
      end

      def header? = @block.header?

      def problems = @block.objections.map { |objection| to_comment.problem([objection]) }

      def to_comment
        snippet = @block.snippet
        Comment.new(place: @place, name: @name, notice: snippet.notice, text: snippet.cover(markdown), home: "sig#{@place.file.delete_prefix('lib')}s", removal: @block.removal(@place))
      end

      private def markdown = (@comment.format == "markdown") ? @comment.text : Markdown.from(@comment.parse)
    end
  end
end
