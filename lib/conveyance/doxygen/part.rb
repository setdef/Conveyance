# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Part < Data.define(:text)
      LITERAL = /\A(?:u8|[uUL])?R?(["'])(.*?)\1?\z/m

      # What most parts are: a word, or space.
      PLAIN = /\A[\w\s]*\z/

      private_constant :LITERAL, :PLAIN

      def lines = "\n" * text.count("\n")

      def to_s
        # What is in a literal decides nothing, and Doxygen could take it for a comment. Outside
        # comments, no character is left that could start a command or a directive.
        return text if text.match?(PLAIN)

        quote, inside = text.match(LITERAL)&.captures
        quote ? "#{quote}#{inside.to_s.gsub(/\W/, '_')}#{quote}#{lines}" : text.delete("\\\\@'#")
      end
    end
  end
end
