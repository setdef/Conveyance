# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Comments
      attr_reader :last_line

      def initialize(number, vocabulary, copy)
        @number = number
        @vocabulary = vocabulary
        @copy = copy
        @waiting = Waiting.new(copy)
        @sections = Sections.new(snippet: false, hidden: false)
        @last_line = 0
      end

      def found = @waiting.found

      def code_follows(&) = @waiting.code_follows(&)

      def include_follows = @waiting.include_follows

      def take(remark, stretch, piece, branches)
        text = remark.text
        @sections = @sections.behind(text)
        return unless @vocabulary.documentation?(text)

        words = Words.in(text)
        section = words.section
        blank = branches.blank?
        return (hide(section, piece) unless blank) if section

        document(DocComment.new(span: stretch.span(text), words:, mark: Mark.new(number: "#{@number}n#{piece}"), nesting: branches.here, sections: @sections, unread: blank), piece) if words.about_code?(@vocabulary, alone: remark.apart)
      end

      private def hide(section, piece)
        @sections = @sections.into(section)
        @copy.mark(piece, "/** \\#{section} */")
      end

      private def document(comment, piece)
        @last_line = comment.last_line
        nesting = comment.nesting
        return if nesting.blocks.own? || (comment.unread && nesting.inside?)

        @waiting.add(comment, piece)
      end
    end
  end
end
