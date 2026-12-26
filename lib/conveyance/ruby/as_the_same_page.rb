# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsTheSamePage
      INCLUDE = Objection.new(HiddenLines::INCLUDE, "has an :include: line, which RDoc doesn't follow in a signature file. Write out the text it includes")

      private_constant :INCLUDE

      def without_files(text) = text.gsub(/#{HiddenLines::INCLUDE}.*/, "#")

      def misreading(_comments) = ""

      def objections(comment) = [INCLUDE.to(comment)].compact

      def unprinted = HiddenLines::HIDDEN

      def carry(_parts, comment) = RbsComment.saying(MarkedComment.of(comment).to_markdown)

      def seen(subject, _texts) = SeenText.new(html: subject.html).to_s
    end
  end
end
