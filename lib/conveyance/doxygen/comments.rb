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

      def take(remark, stretch, piece, nesting)
        text = remark.text
        @sections = @sections.behind(text)
        return unless @vocabulary.documentation?(text)

        words = Words.in(text)
        section = words.section
        return hide(section, piece) if section

        document(DocComment.new(span: stretch.span(text), words:, mark: Mark.new(number: "#{@number}n#{piece}"), nesting:, sections: @sections), piece) if words.about_code?(@vocabulary, alone: remark.apart)
      end

      private def hide(section, piece)
        @sections = @sections.into(section)
        @copy.mark(piece, "/** \\#{section} */")
      end

      private def document(comment, piece)
        @last_line = comment.last_line
        return if comment.nesting.blocks.own?

        @found << comment
        @copy.mark(piece, comment.in_copy)
      end
    end
  end
end
