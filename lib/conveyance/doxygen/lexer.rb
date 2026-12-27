# frozen_string_literal: true

require "strscan"

module Conveyance
  class Doxygen
    class Lexer
      # Nothing but a blank line or a directive comes next.
      APART = /[ \t]*(?:\n[ \t]*(?:\n|\#|\z)|\z)/

      private_constant :APART

      def initialize(file, text)
        @file = file
        @scanner = StringScanner.new(text, fixed_anchor: true)
        @position = Position.new(text)
      end

      def each
        while (text = @scanner.scan(Token::PATTERN))
          yield kind, text
          @position.pass(text)
        end
      end

      def span(text) = Span.new(place: Place.new(file: @file, line: @position.line), before: @position.before, text:, after: @scanner.check(/[^\n]*/).to_s)

      def apart? = !@scanner.match?(APART).nil?

      private def kind = %w[directive comment].find { |name| @scanner[name] } || "code"
    end
  end
end
