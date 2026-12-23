# frozen_string_literal: true

module Conveyance
  class Ruby
    class CommentBlock < Data.define(:above, :text, :below, :snippet)
      # A copyright notice without an SPDX tag.
      COPYRIGHT = /^[ \t]*#*[^\w\n#©]*(?:©|\(c\) ?\d|(?i:copyright)\b[^\w\n]*(?:[A-Z\d©]|\(c\)))/

      # Text with the start or the end of a snippet somewhere below it.
      SPLIT = /^[^\w\n]*(?!SPDX-)\w.*\n(?:.*\n)*?[^\w\n]*SPDX-Snippet(?:Begin|End)\b/

      OBJECTIONS = {
        Directives::INCLUDE => "has an :include: line, which RDoc doesn't follow in a signature file. Write out the text it includes",
        COPYRIGHT => "has a copyright notice in its comment. Put the notice in another comment, with a blank line below it",
        SPLIT => "has a comment that an SPDX snippet starts or ends in. Move that mark out of the comment",
      }.freeze

      private_constant :COPYRIGHT, :SPLIT, :OBJECTIONS

      def header?
        # RDoc takes the notice at the top of a file for the documentation of
        # whatever comes first.
        below.strip.empty? && text.match?(COPYRIGHT)
      end

      def objections = OBJECTIONS.filter_map { |pattern, objection| objection if text.match?(pattern) }

      def removal(place) = Edit.new(place:, count: text.lines.size, lines: StayingLines.new(text, above).to_a)
    end
  end
end
