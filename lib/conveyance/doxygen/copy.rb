# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Copy
      def initialize(file, text, number, vocabulary)
        @file = file
        @vocabulary = vocabulary
        @code = Code.new(file.match?(SourcePath::HEADER))
        @comments = DocComments.new(number)
        @lexer = Lexer.new(file, text)
        @lexer.each { |kind, part| take(kind, part) }
      end

      def to_s = @code.pieces.with(@comments.read_as(@vocabulary))

      def comments = @comments.about_code(@vocabulary)

      def documentation = @comments.documentation(@vocabulary)

      def unclosed = @code.unclosed&.then { |line| UnclosedBrace.new(file: @file, line:) }

      private def take(kind, text)
        case kind
        when "comment" then comment(text)
        when "directive" then @code.direct(text)
        else @code.take(text)
        end
      end

      private def comment(text)
        piece = @code.pass(text)
        @comments.pass(text)
        @comments.take(@lexer.span(text), piece, apart: @lexer.apart?, parameter: @code.parameters?, own: @code.own?) if @code.read? && @vocabulary.documentation?(text)
      end
    end
  end
end
