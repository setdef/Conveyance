# frozen_string_literal: true

module Conveyance
  class Ruby
    class Declaration < Data.define(:place, :names, :margin, :comment)
      def text = comment.chomp

      def document(comment)
        lines = RbsComment.new(text: comment.text).lines(margin)
        notice = RbsComment.new(text: comment.notice).lines(margin)
        # RBS reads only what is right above a declaration as its comment.
        lines.unshift(*notice, "") if notice.any?
        [Edit.new(place:, count: 0, lines:)]
      end

      def undocument
        height = comment.lines.size
        [Edit.new(place: place.with(line: place.line - height), count: height, lines: [])]
      end
    end
  end
end
