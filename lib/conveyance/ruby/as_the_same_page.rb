# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsTheSamePage
      LINE = /^[ \t]*#*[ \t]*(?=:include:)/

      INCLUDE = Objection.new(LINE, "has an :include: line, which RDoc doesn't follow in a signature file. Write out the text it includes")

      private_constant :LINE, :INCLUDE

      def without_files(text) = text.gsub(/#{LINE}.*/, "#")

      def misreading(_comments) = ""

      def objections(comment) = [INCLUDE.to(comment)].compact

      def unprinted = HiddenLines::HIDDEN

      def carry(_parts, comment) = RbsComment.saying(MarkedComment.of(comment).to_markdown)

      def revealed(_parts, _comment) = ""

      def seen(subject, _texts) = SeenText.new(html: subject.html).to_s
    end
  end
end
