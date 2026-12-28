# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Literal < Part
      QUOTED = /\A(?:u8|[uUL])?R?(["'])(.*?)\1?\z/m

      private_constant :QUOTED

      def code = text.b.gsub(/[^\w"'\n]/n, " ")

      def to_s
        # What is in a literal decides nothing, and Doxygen could take it for a comment. Outside
        # comments, no character is left that could start a command or a directive.
        quote, inside = text.match(QUOTED)&.captures
        quote ? "#{quote}#{inside.to_s.gsub(/\W/, '_')}#{quote}#{lines}" : text.delete("\\\\@'#")
      end
    end
  end
end
