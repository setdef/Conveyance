# frozen_string_literal: true

module Conveyance
  class Ruby
    class CommentBlock < Data.define(:above, :parts, :below, :snippet)
      # A copyright notice without an SPDX tag.
      COPYRIGHT = /^[ \t]*#*[^\w\n#©]*(?:©|\(c\) ?\d|(?i:copyright)\b[^\w\n]*(?:[A-Z\d©]|\(c\)))/

      # Text with the start or the end of a snippet somewhere below it.
      SPLIT = /^[^\w\n]*(?!SPDX-)\w.*\n(?:.*\n)*?[^\w\n]*SPDX-Snippet(?:Begin|End)\b/

      OBJECTIONS = [
        Objection.new(Directives::INCLUDE, "has an :include: line, which RDoc doesn't follow in a signature file. Write out the text it includes"),
        Objection.new(COPYRIGHT, "has a copyright notice in its comment. Put the notice in another comment, with a blank line below it"),
        Objection.new(SPLIT, "has a comment that an SPDX snippet starts or ends in. Move that mark out of the comment"),
      ].freeze

      # Those to a line in what would move.
      DOUBTS = [
        Objection.new(Directives::EDITOR, "has a line for an editor in its comment. Put that line in another comment above this one, with a blank line between them"),
        Objection.new(Directives::UNCLEAR, "has a line that looks like a directive for a tool, %<name>s. Put it below a line that is only #--, or reword it if it is documentation"),
      ].freeze

      private_constant :COPYRIGHT, :SPLIT, :OBJECTIONS, :DOUBTS

      def text = parts.text

      def header?
        # RDoc takes the notice at the top of a file for the documentation of
        # whatever comes first.
        below.strip.empty? && text.match?(COPYRIGHT)
      end

      def objections = OBJECTIONS.filter_map { |objection| objection.to(text) } + DOUBTS.filter_map { |doubt| doubt.to(parts.documentation) }

      def removal(place) = Edit.new(place:, count: parts.height, lines: StayingLines.new(parts, above).to_a)
    end
  end
end
