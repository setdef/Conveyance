# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Comments
      attr_reader :found, :last_line

      def initialize(number, vocabulary, copy)
        @number = number
        @vocabulary = vocabulary
        @copy = copy
        @sections = Sections.new(snippet: false, hidden: false)
        @found = []
        @last_line = 0
      end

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
        unread = comment.unread
        return if nesting.blocks.own? || (unread && nesting.inside?)

        @found << comment
        @copy.mark(piece, comment.in_copy) unless unread
      end
    end
  end
end
