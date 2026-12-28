# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CodeReader
      def initialize(code, comments, waiting)
        @code = code
        @comments = comments
        @waiting = waiting
        @branches = Branches.new(code.copy)
        @punctuation = Punctuation.new(code, @branches)
      end

      def read(text)
        Lexer.new(text).each do |part|
          case part
          when Remark then comment(part)
          when Directive then directive(part)
          else code(part)
          end
        end
        @waiting.code_follows
        @branches.here
      end

      private def comment(remark)
        piece = @code.add(remark)
        @comments.take(remark, @code.draft.last, piece, @branches) unless @branches.off?
      end

      private def directive(directive)
        @waiting.include_follows if directive.include_line?
        @branches.take(directive)
        @code.add(@branches.read(directive))
        @code.draft.split unless @branches.here.inside?
      end

      private def code(part)
        piece = @code.add(@branches.read(part))
        sign = part.sign
        return unless sign && !@branches.blank?

        @waiting.code_follows
        @punctuation.take(part.text, Sign.new(text: sign, piece:))
      end
    end
  end
end
