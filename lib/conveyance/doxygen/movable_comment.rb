# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MovableComment < Data.define(:comment, :homes)
      def on(name)
        span = comment.span
        Comment.new(place: span.place, name:, notice: "", text: comment.words.to_s, lines: span.lines, homes:, removal: span.removal, revealed: "")
      end
    end
  end
end
