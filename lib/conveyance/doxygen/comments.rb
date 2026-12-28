# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Comments
      def initialize(number, vocabulary, code, waiting)
        @number = number
        @vocabulary = vocabulary
        @code = code
        @branches = code.branches
        @waiting = waiting
        @sections = Sections.new(snippet: false, hidden: false)
      end

      def take(remark)
        piece = @code.add(remark)
        text = remark.text
        return if @branches.off?

        @sections = @sections.behind(text)
        return unless @vocabulary.documentation?(text)

        words = Words.in(text)
        section = words.section
        return hide(section, piece) if section

        @waiting.add(comment(text, words, piece), piece) if words.about_code?(@vocabulary, alone: remark.apart)
      end

      private def comment(text, words, piece)
        DocComment.new(span: @code.span(text), words:, mark: Mark.new(number: "#{@number}n#{piece}"), surroundings:)
      end

      private def surroundings = Surroundings.new(nesting: @branches.here, sections: @sections, unread: @branches.blank?)

      private def hide(section, piece)
        return if @branches.blank?

        @sections = @sections.into(section)
        @code.copy.mark(piece, "/** \\#{section} */")
      end
    end
  end
end
