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
          else code(part)
          end
        end
        @branches.here
      end

      private def comment(remark)
        piece = @code.add(remark)
        @comments.take(remark, @code.draft.last, piece, @branches.here) unless @branches.blank?
      end

      private def directive(directive)
        @branches.take(directive)
        @code.add(@branches.read(directive))
        @code.draft.split unless @branches.here.inside?
      end

      private def code(part)
        piece = @code.add(@branches.read(part))
        sign = part.sign
        @punctuation.take(part.text, Sign.new(text: sign, piece:)) if sign && !@branches.blank?
      end
    end
  end
end
