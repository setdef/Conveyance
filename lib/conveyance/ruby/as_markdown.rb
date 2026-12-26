# frozen_string_literal: true

module Conveyance
  class Ruby
    class AsMarkdown < AsWritten
      def carry(parts, comment)
        written = super
        markings = RdocMarkings.new(written.text, comment)
        markings.misread? ? converted(comment, markings) : written
      rescue ::Racc::ParseError
        # RDoc can't print a comment with a mistake in its RD, so no Markdown is nearer.
        super
      end

      private def converted(comment, markings)
        # RDoc prints a call sequence in place of the method's name, above its comment.
        parts = [markings.calls.gsub(/^(?=.)/, "    "), MarkedComment.of(comment).to_markdown, HiddenNote.new(text: markings.unprinted).to_s]
        RbsComment.saying(parts.reject(&:empty?).join("\n\n"))
      end
    end
  end
end
