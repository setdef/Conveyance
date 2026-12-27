# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Drafts
      def initialize(lines, lexer)
        @lines = lines
        @lexer = lexer
        forget
      end

      def forget = @draft = @above = nil

      def add(text)
        draft = @draft ||= StatementDraft.new(@lines.site(@lexer.span(text)), above: @above)
        draft.tap { |statement| statement.add(text) }
      end

      def space(text)
        # Whatever is behind a label of a class or a macro that starts a part of the file,
        # there is a space in between.
        return forget if @draft&.apart?

        line_end if text == "\n"
      end

      private def line_end
        # A macro with a blank line below it is no part of what comes then.
        line = @draft
        return if line && !line.macro?

        @above = line
        @draft = nil
      end
    end
  end
end
