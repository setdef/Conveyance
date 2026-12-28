# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CodeFile
      attr_reader :statements

      def initialize(file, text, number, vocabulary)
        lines = Lines.new(file, text)
        code = Code.new(lines, header: file.match?(SourcePath::HEADER))
        @file = file
        @unity = UnitTest.unity?(text)
        @copy = code.copy
        @waiting = Waiting.new(code)
        CodeReader.new(code, Comments.new(number, vocabulary, code, @waiting), @waiting).read(text)
        @waiting.code_follows("")
        @end = code.branches.here
        @statements = Statements.new(code.statements, lines)
      end

      def comments = @waiting.found.keys

      def copy = @copy.to_s

      def below(comment)
        code = @statements.below(comment.last_line)&.code || TightCode.new(text: "")
        CommentedCode.new(code:, unit_test: UnitTest.new(code:, unity: @unity), call: @waiting.found[comment])
      end

      def confirm
        brace = @end.blocks.outermost or return
        UnclosedBrace.new(place: Place.new(file: @file, line: @copy.line(brace.piece))).above(@waiting.last_line)
      end
    end
  end
end
