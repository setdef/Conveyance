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
        @comments.code_follows { nil }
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
        sign = part.sign
        return @code.add(part) unless sign

        text = part.text
        below_call(text)
        @punctuation.take(text, Sign.new(text: sign, piece: @code.add(part)))
      end

      private def below_call(text)
        blocks = @branches.blocks
        @code.end_call(blocks, text)
        @comments.code_follows { @code.call_above(blocks, text) }
      end
    end
  end
end
