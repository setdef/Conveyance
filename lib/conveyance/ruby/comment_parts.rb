# frozen_string_literal: true

module Conveyance
  class Ruby
    class CommentParts < Data.define(:text, :directives)
      def height = text.lines.size

      def hidden = text.gsub(Directives::HIDDEN).to_a

      def tools = printed.gsub(directives).to_a

      def documentation = printed.gsub(directives, "")

      private def printed = text.gsub(Directives::HIDDEN, "")
    end
  end
end
