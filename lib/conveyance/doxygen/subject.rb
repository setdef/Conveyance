# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Subject < Data.define(:command)
      # Doxygen reads on to the end of the line, and on the next one behind a backslash. An open
      # parenthesis goes on there too, except behind \overload.
      COMMAND = /#{Command::START}(?<command>overload[ \t]+\S(?:\\\n|.)*+|(?:fn|var|property|namespace)\b(?:\\\n|[^\n(]|(?<list>\((?:[^()]++|\g<list>)*+(?:\)|\z)))*+)/

      # Would start or end a comment.
      EDGE = %r{(?<=/)(?=\*)|(?<=\*)(?=/)}

      private_constant :COMMAND, :EDGE

      def self.in(text) = text[COMMAND, "command"]&.then { |command| new(command:) }

      def mark_in(copy, piece, mark)
        pair = MarkPair.new(mark:)
        copy.mark(piece, "/** #{pair.said} #{self} */")
        # Doxygen takes a comment above one with a command for a part of that. The last piece is
        # right above the code, below every other comment.
        copy.add("/** #{pair.below} */ ")
      end

      def to_s
        # It is code from a comment, so it goes into the copy as code does.
        "\\#{Lexer.new(command.gsub(/\\?\n/, ' ')).map(&:to_s).join.gsub(EDGE, ' ')}"
      end
    end
  end
end
