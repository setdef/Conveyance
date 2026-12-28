# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Statements
      def initialize(classes, lines)
        @found = classes.keys
        @free = classes.reject { |_statement, type| type }.keys
        @whole = WholeLines.new(lines)
        # Doxygen has thousands of members in a large header, and each can be looked up by its line.
        @over = @found.flat_map { |statement| statement.lines.map { |line| [line, statement] } }.group_by(&:first).transform_values { |pairs| pairs.map(&:last) }
      end

      def like(pattern) = @found.select { |statement| statement.match?(pattern) }

      def declaration(word)
        pattern = Pattern.new(word).declaration
        @free.find { |statement| statement.match?(pattern) }
      end

      def of(line, word)
        # What a macro stands for isn't in the text, so its line has to do.
        name = Pattern.new(word).name
        @over[line]&.find { |statement| statement.match?(name) } || @whole.statement(line)
      end

      def below(line) = @found.find { |statement| statement.last_line >= line }
    end
  end
end
