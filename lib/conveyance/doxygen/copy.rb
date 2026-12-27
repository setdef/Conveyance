# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Copy
      def initialize(file, text, number, vocabulary)
        @vocabulary = vocabulary
        @code = Code.new
        @comments = DocComments.new(number)
        @lexer = Lexer.new(file, text)
        @lexer.each { |kind, part| take(kind, part) }
      end

      def to_s = @code.pieces.with(@comments.read_as(@vocabulary))

      def comments = @comments.about_code(@vocabulary)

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
        @comments.take(@lexer.span(text), piece, apart: @lexer.apart?, parameter: @code.parameters?) if @code.read? && CommentStyle.of(text).doxygen?
      end
    end
  end
end
