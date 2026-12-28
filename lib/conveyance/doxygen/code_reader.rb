# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CodeReader
      def initialize(code, comments)
        @code = code
        @comments = comments
        @branches = Branches.new(code.copy)
        @punctuation = Punctuation.new(code, @branches)
      end

      def read(text)
        Lexer.new(text).each do |part|
          case part
          when Remark then comment(part)
          when Directive then directive(part)
          else code(@branches.read(part))
          end
        end
        @comments.code_follows
        @branches.here
      end

      private def comment(remark)
        piece = @code.add(remark)
        @comments.take(remark, @code.draft.last, piece, @branches) unless @branches.off?
      end

      private def directive(directive)
        @comments.include_follows if directive.include_line?
        @branches.take(directive)
        @code.add(@branches.read(directive))
        @code.draft.split unless @branches.inside?
      end

      private def code(part)
        piece = @code.add(part)
        sign = part.sign or return

        @comments.code_follows
        @punctuation.take(part.text, Sign.new(text: sign, piece:))
      end
    end
  end
end
