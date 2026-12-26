# frozen_string_literal: true

module Conveyance
  class Ruby
    class CommentBlock < Data.define(:place, :above, :parts, :below, :snippet)
      def text = parts.text

      def header?
        # RDoc takes the notice at the top of a file for the documentation of
        # whatever comes first.
        below.strip.empty? && text.match?(Notices::COPYRIGHT)
      end

      def objections(manner) = manner.objections(text) + Objections.new(parts, staying).to_a

      def carried(comment, manner) = snippet.cover(manner.carry(parts, comment))

      def comment_on(name, carried, revealed) = Comment.new(place:, name:, notice: snippet.notice, text: carried.words, lines: carried.lines, home:, removal:, revealed:)

      def removal = Edit.new(place:, count: parts.height, lines: staying)

      private def home = "sig#{place.file.delete_prefix('lib')}s"

      private def staying = StayingLines.new(parts, above).to_a
    end
  end
end
