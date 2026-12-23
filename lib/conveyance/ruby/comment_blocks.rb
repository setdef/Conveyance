# frozen_string_literal: true

module Conveyance
  class Ruby
    class CommentBlocks
      COMMENT = /=begin(?:.*\n)*?=end.*\n?|(?:[ \t]*#.*\n?)+/

      private_constant :COMMENT

      def initialize(text)
        @lines = text.lines
        @snippets = Snippets.new(text).by_line
      end

      def at(line)
        above = TextAbove.new(lines: @lines.take(line - 1))
        parts = CommentParts.new(text: @lines.drop(line - 1).join[COMMENT].to_s, directives: above.directives)
        below = line - 1 + parts.height
        CommentBlock.new(above:, parts:, below: @lines[below].to_s, snippet: @snippets.fetch(below - 1))
      end
    end
  end
end
