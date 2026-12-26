# frozen_string_literal: true

module Conveyance
  class Ruby
    class RubyText
      include RdocSource

      # What some editors put in front of a file's text.
      BYTE_ORDER_MARK = "\uFEFF"

      private_constant :BYTE_ORDER_MARK

      attr_reader :file, :loaded

      def initialize(file, text, manner = AsTheSamePage.new)
        @file = file
        @manner = manner
        @loaded = LoadedText.new(text: text.delete_prefix(BYTE_ORDER_MARK))
        # RDoc drops these too, then takes the file's markup from the first comment
        # that is left.
        @text = @loaded.gap + ::RDoc::Encoding.remove_magic_comment(@loaded.below)
        @blocks = CommentBlocks.new(file, @text, manner.unprinted)
      end

      def read_into(_declarations)
        # A Ruby file has no declarations to add.
        error = Program.new(text: loaded.text).error
        refuse(error.location, "Ruby (#{error.message}). Correct it, or have RDoc leave it out in .rdoc_options or a .document file") if error
      end

      def parser = ::RDoc::Parser::Ruby

      def readable = ReadableText.new(text: @manner.without_files(@text)).to_s

      def block_at(line) = @blocks.at(line)

      def words(comment)
        words = block_at(comment.line).carried(comment, @manner).words
        # As RDoc has the text of a comment that it reads.
        ::RDoc::Comment.new(words).normalize.text
      end
    end
  end
end
