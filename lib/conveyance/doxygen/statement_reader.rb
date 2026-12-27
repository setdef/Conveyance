# frozen_string_literal: true

module Conveyance
  class Doxygen
    class StatementReader
      attr_reader :found

      def initialize(lines, lexer)
        @drafts = Drafts.new(lines, lexer)
        @lexer = lexer
        @nesting = Nesting.none
        @enclosing = Enclosing.new
        @found = []
        lexer.each { |kind, part| take(kind, part) unless kind == "comment" }
      end

      private def take(kind, text)
        return code(text) if kind.nil? && text.match?(/\S/)
        return if @nesting.inside?

        kind ? @drafts.forget : @drafts.space(text)
      end

      private def code(text)
        draft = @drafts.add(text)
        @nesting = @nesting.take(text, 0)
        return unless @nesting.whole?(text)

        statement = draft.ended_by(@lexer.span(text), @enclosing.type)
        @found << statement
        @enclosing.pass(text, statement.code)
        @drafts.forget
      end
    end
  end
end
