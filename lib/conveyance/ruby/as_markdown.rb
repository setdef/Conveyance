# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsMarkdown < AsWritten
      def carry(parts, comment)
        markings = parts.markings(comment)
        markings.misread? ? RbsComment.saying(markings.around(MarkedComment.of(comment).to_markdown)) : super
      rescue ::Racc::ParseError, NoMethodError
        # RDoc can't print RD with a mistake in it, a file that it includes, or a footnote
        # at its start, so no Markdown is nearer.
        raise unless comment.format == "rd"

        super
      end
    end
  end
end
