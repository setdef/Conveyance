# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsMarkdown < AsWritten
      def carry(parts, comment)
        markings = parts.markings(comment)
        markings.misread? ? markings.around(MarkedComment.of(comment).to_markdown) : super
      rescue
        # RDoc can't print RD with a mistake in it, a file that it includes, or a footnote
        # at its start, nor TomDoc with an indented line of only `Examples`, so no Markdown
        # is nearer.
        raise unless %w[rd tomdoc].include?(comment.format)

        super
      end
    end
  end
end
