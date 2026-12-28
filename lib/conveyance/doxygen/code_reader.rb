# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CodeReader
      def initialize(code, comments, waiting)
        @comments = comments
        @directives = Directives.new(code, waiting)
        @punctuation = Punctuation.new(code, waiting)
      end

      def read(text)
        Lexer.new(text).each do |part|
          case part
          when Remark then @comments.take(part)
          when Directive then @directives.take(part)
          else @punctuation.take(part)
          end
        end
      end
    end
  end
end
