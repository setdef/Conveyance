# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Statements
      def initialize(found, lines)
        @found = found.keys
        @free = @found.reject { |statement| found[statement] }
        @whole = WholeLines.new(lines)
      end

      def like(pattern) = @found.select { |statement| statement.code.match?(pattern) }

      def declaration(word)
        pattern = Pattern.new(word).declaration
        @free.find { |statement| statement.code.match?(pattern) }
      end

      def of(line, word)
        # What a macro stands for isn't in the text, so its line has to do.
        name = Pattern.new(word).name
        @found.find { |statement| statement.covers?(line) && statement.code.match?(name) } || @whole.statement(line)
      end

      def below(line) = @found.find { |statement| statement.place.line >= line }
    end
  end
end
