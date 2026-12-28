# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Comments
      def initialize(number, vocabulary, code, waiting)
        @number = number
        @vocabulary = vocabulary
        @code = code
        @waiting = waiting
        @place = CommentedPlace.new(code)
      end

      def take(remark)
        piece = @code.add(remark)
        text = remark.text
        return if @place.off?

        @place.pass(text)
        return unless @vocabulary.documentation?(text)

        words = Words.in(text)
        section = words.section
        return @place.enter(section, piece) if section

        @waiting.add(comment(text, words, piece), piece) if words.about_code?(@vocabulary, alone: remark.apart)
      end

      private def comment(text, words, piece)
        DocComment.new(span: @code.span(text), words:, subject: words.subject, mark: Mark.new(number: "#{@number}n#{piece}"), surroundings: @place.surroundings)
      end
    end
  end
end
