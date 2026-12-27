# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StatementReader
      attr_reader :found

      def initialize(lines, lexer)
        @lines = lines
        @nesting = Nesting.none
        @found = []
        lexer.each { |kind, part| take(kind, part, lexer) unless kind == "comment" }
      end

      private def take(kind, text, lexer)
        if kind == "directive"
          @draft = nil unless @nesting.inside?
        elsif text.match?(/\S/)
          code(text, lexer.span(text))
        elsif @draft&.apart?
          # Whatever is behind a label of a class or such a macro, there is a space in between.
          @draft = nil
        end
      end

      private def code(text, span)
        draft = @draft ||= StatementDraft.new(@lines.site(span.place, span.before))
        draft.add(text)
        @nesting = @nesting.take(text, 0)
        return unless @nesting.whole?(text)

        @found << draft.ended_by(span)
        @draft = nil
      end
    end
  end
end
