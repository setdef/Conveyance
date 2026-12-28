# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CodeFile
      attr_reader :statements

      def initialize(file, text, number, vocabulary)
        lines = Lines.new(file, text)
        @code = Code.new(lines, header: file.match?(SourcePath::HEADER))
        @file = file
        @unity = UnitTest.unity?(text)
        @waiting = Waiting.new(@code)
        CodeReader.new(@code, Comments.new(number, vocabulary, @code, @waiting), @waiting).read(text)
        @waiting.code_follows("")
        @statements = Statements.new(@code.statements, lines)
      end

      def comments = @waiting.found.keys

      def copy = @code.copy.to_s

      def below(comment)
        code = @statements.below(comment.last_line)&.code || TightCode.none
        CommentedCode.new(code:, unity: @unity, call: @waiting.found[comment])
      end

      def confirm
        line = @code.open_line
        UnclosedBrace.new(place: Place.new(file: @file, line:)).above(@waiting.last_line) if line
      end
    end
  end
end
