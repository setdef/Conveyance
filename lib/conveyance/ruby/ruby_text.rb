# frozen_string_literal: true

module Conveyance
  class Ruby
    class RubyText
      include RdocSource

      COMMENT = /=begin(?:.*\n)*?=end.*\n?|(?:[ \t]*#.*\n?)+/

      # What some editors put in front of a file's text. RDoc drops it.
      BYTE_ORDER_MARK = "\uFEFF"

      private_constant :COMMENT, :BYTE_ORDER_MARK

      attr_reader :file

      def initialize(file, text)
        @file = file
        @text = text.delete_prefix(BYTE_ORDER_MARK)
        @lines = @text.lines
        @snippets = Snippets.new(@text).by_line
      end

      def parser = ::RDoc::Parser::Ruby

      def readable = ReadableText.new(text: @text).to_s

      def block_at(line)
        start = line - 1
        text = @lines.drop(start).join[COMMENT].to_s
        below = start + text.lines.size
        CommentBlock.new(above: TextAbove.new(lines: @lines.take(start)), text:, below: @lines[below].to_s, snippet: @snippets.fetch(below - 1))
      end
    end
  end
end
