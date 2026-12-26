# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsMarkdown < AsWritten
      def carry(parts, comment)
        markings = parts.markings(comment)
        markings.misread? ? RbsComment.saying(markings.around(MarkedComment.of(comment).to_markdown)) : super
      rescue ::Racc::ParseError
        # RDoc can't print a comment with a mistake in its RD, so no Markdown is nearer.
        super
      end
    end
  end
end
