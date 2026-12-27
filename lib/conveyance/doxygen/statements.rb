# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Statements
      def initialize(file, text)
        @lines = Lines.new(text)
        @found = StatementReader.new(@lines, Lexer.new(file, text)).found
      end

      def like(pattern) = @found.select { |statement| statement.code.match?(pattern) }

      def of(place, word)
        # What a macro stands for isn't in the text, so its line has to do.
        line = place.line
        like(Pattern.new(word).name).find { |statement| statement.covers?(line) } || @lines.statement(place)
      end

      def below(line) = @found.find { |statement| statement.place.line >= line }
    end
  end
end
