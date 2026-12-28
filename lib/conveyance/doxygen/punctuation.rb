# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Punctuation
      def initialize(code, waiting)
        @code = code
        @branches = code.branches
        @waiting = waiting
        # The types that a source file defines stay in it, and so do their comments.
        @callback = CallbackType.new(code.copy) if code.header
      end

      def take(code)
        part = @branches.read(code)
        last = part.sign
        return @code.add(part) unless last

        text = part.text
        @waiting.code_follows(text)
        sign = Sign.new(text: last, piece: @code.add(part))
        @callback&.take(text, sign.piece)
        pass(sign)
      end

      private def pass(sign)
        around = @branches.blocks
        @branches.behind(sign) { @code.block(sign.piece) }
        @code.finish(around) if sign.end? && !@branches.inside?
      end
    end
  end
end
