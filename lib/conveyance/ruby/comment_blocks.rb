# frozen_string_literal: true

module Conveyance
  class Ruby
    class CommentBlocks
      COMMENT = /=begin(?:.*\n)*?=end.*\n?|(?:[ \t]*#.*\n?)+/

      private_constant :COMMENT

      def initialize(file, text, unprinted)
        @file = file
        @unprinted = unprinted
        @lines = text.lines
        @snippets = Snippets.new(text).by_line
      end

      def at(line)
        start = line - 1
        above = TextAbove.new(lines: @lines.take(start))
        parts = CommentParts.new(text: comment_from(start), unprinted: @unprinted, directives: above.directives)
        below = start + parts.height
        CommentBlock.new(place: Place.new(file: @file, line:), above:, parts:, below: @lines[below].to_s, snippet: @snippets.fetch(below - 1))
      end

      private def comment_from(start) = @lines.drop(start).join[COMMENT].to_s
    end
  end
end
