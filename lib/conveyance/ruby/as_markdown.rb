# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsMarkdown < AsWritten
      IN_SOURCE = "the source of RDoc's pages has the text between #-- and #++ of %s, once it is in a signature file, and ri prints it"

      private_constant :IN_SOURCE

      def carry(parts, comment) = converted(parts, comment) || super

      def revealed(parts, comment)
        shown = super
        (shown.empty? || !converted(parts, comment)) ? shown : IN_SOURCE
      end

      private def converted(parts, comment)
        markings = parts.markings(comment)
        RbsComment.saying(markings.around(MarkedComment.of(comment).to_markdown)) if markings.misread?
      rescue
        # RDoc can't print RD with a mistake in it, a file that it includes, or a footnote
        # at its start, so no Markdown is nearer.
        raise unless comment.format == "rd"
      end
    end
  end
end
