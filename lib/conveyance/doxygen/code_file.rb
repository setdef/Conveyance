# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CodeFile
      attr_reader :comments, :statements

      def initialize(file, text, number, vocabulary)
        lines = Lines.new(file, text)
        code = Code.new(lines, header: file.match?(SourcePath::HEADER))
        waiting = Waiting.new(code.copy)
        comments = Comments.new(number, vocabulary, code.copy, waiting)
        @file = file
        @unity = UnitTest.unity?(text)
        @copy = code.copy
        @end = CodeReader.new(code, comments, waiting).read(text)
        @comments = waiting.found
        @last_line = comments.last_line
        @statements = Statements.new(code.statements, lines)
      end

      def copy = @copy.to_s

      def below(comment)
        code = @statements.below(comment.last_line)&.code || TightCode.new(text: "")
        CommentedCode.new(code:, unit_test: UnitTest.new(code:, unity: @unity))
      end

      def confirm
        brace = @end.blocks.outermost or return
        UnclosedBrace.new(place: Place.new(file: @file, line: @copy.line(brace.piece))).above(@last_line)
      end
    end
  end
end
