# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsTheSamePage
      def unprinted = HiddenLines::HIDDEN

      def carry(_parts, comment) = RbsComment.saying(MarkedComment.of(comment).to_markdown)

      def seen(subject, _texts) = SeenText.new(html: subject.html).to_s
    end
  end
end
