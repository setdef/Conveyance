# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsWritten
      SHOWN = "RDoc's pages show the text between #-- and #++ of %s, once it is in a signature file"

      private_constant :SHOWN

      def misreading(_comments) = ""

      def objections(_comment) = []

      def without_files(text)
        # RDoc takes a directive with a backslash before it for text.
        text.gsub(HiddenLines::INCLUDE) { |mark| "#{mark}\\" }
      end

      def unprinted = ToolSection::ALL

      def carry(parts, _comment) = RbsComment.of(parts.moving)

      def revealed(parts, comment) = parts.markings(comment).hidden? ? SHOWN : ""

      def seen(subject, texts) = subject.comments.map { |comment| texts.words(comment) }.join
    end
  end
end
