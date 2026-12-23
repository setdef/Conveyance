# frozen_string_literal: true

module Conveyance
  class Ruby
    class RubyText
      include RdocSource

      # What some editors put in front of a file's text.
      BYTE_ORDER_MARK = "\uFEFF"

      private_constant :BYTE_ORDER_MARK

      attr_reader :file

      def initialize(file, text)
        @file = file
        # RDoc drops both, then takes the file's markup from the first comment that
        # is left.
        @text = ::RDoc::Encoding.remove_magic_comment(text.delete_prefix(BYTE_ORDER_MARK))
        @blocks = CommentBlocks.new(@text)
      end

      def parser = ::RDoc::Parser::Ruby

      def readable = ReadableText.new(text: @text).to_s

      def block_at(line) = @blocks.at(line)
    end
  end
end
