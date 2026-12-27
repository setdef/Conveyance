# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Part < Data.define(:text)
      LITERAL = /\A(?:u8|[uUL])?R?(["'])(.*?)\1?\z/m

      private_constant :LITERAL

      def lines = "\n" * text.count("\n")

      def to_s
        # What is in a literal decides nothing, and Doxygen could take it for a comment. Outside
        # comments, no character is left that could start a command or a directive.
        quote, inside = text.match(LITERAL)&.captures
        quote ? "#{quote}#{inside.to_s.gsub(/\W/, '_')}#{quote}#{lines}" : text.delete("\\\\@'#")
      end
    end
  end
end
