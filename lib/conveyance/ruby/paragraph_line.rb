# frozen_string_literal: true

module Conveyance
  class Ruby
    class ParagraphLine < Data.define(:text)
      BLOCK = />|[+*-]\s|:\s|[|:-][\s|:-]*\z|\[[^\]]*\]:/

      FIRST = /\A(\d+(?=\.\s)|(?=\#{1,6}\s|#{BLOCK}))/

      LATER = /\A(\d+(?=\.\s)|(?=\#|#{BLOCK}))/

      UNDERLINE = /\A=+\z/

      private_constant :BLOCK, :FIRST, :LATER, :UNDERLINE

      def first = escape(FIRST)

      def later
        # Markdown has no escape for a `=`.
        text.match?(UNDERLINE) ? "&#61;#{text.delete_prefix('=')}" : escape(LATER)
      end

      private def escape(start)
        before = text[start] or return text
        "#{before}\\#{text.delete_prefix(before)}"
      end
    end
  end
end
