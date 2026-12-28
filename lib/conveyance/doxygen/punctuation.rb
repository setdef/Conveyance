# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Punctuation
      def initialize(code, branches)
        @code = code
        @branches = branches
        # The types that a source file defines stay in it, and so do their comments.
        @callback = CallbackType.new(code.copy) if code.header
      end

      def take(text, sign)
        piece = sign.piece
        around = @branches.here.blocks
        @callback&.take(text, piece)
        @branches.behind(sign) { @code.block(piece) }
        @code.finish(around) if sign.end? && !@branches.here.inside?
      end
    end
  end
end
