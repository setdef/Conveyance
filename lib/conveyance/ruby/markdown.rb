# frozen_string_literal: true

module Conveyance
  class Ruby
    class Markdown < ListMarkdown
      def self.from(document) = document.accept(new).rstrip

      def start_accepting
        super
        # RDoc prints a deeper heading as one of the sixth level.
        @headings.default = @headings[6]
      end

      def accept_heading(heading) = heading.text.empty? ? accept_rule(heading) : super

      def accept_verbatim(_verbatim)
        @res.apart
        super
      end

      def accept_raw(_raw)
        @res.apart
        super
      end

      def accept_block_quote(_block_quote)
        use_prefix
        super
      end

      def accept_paragraph(paragraph) = wrap(attributes(LineEnds.join(paragraph.parts)))

      def use_prefix
        # The first block of an item goes on the line of its mark.
        @res.apart unless @prefix
        super
      end

      def wrap(text)
        @res.apart unless @prefix
        BlockMark.pieces(text).each { |piece| add(piece) }
      end

      private def add(piece)
        # RDoc doesn't take the margin off the lines of an item that has a label.
        @res << piece.to_markdown(Indent.new(mark: @prefix || margin, margin: labeled? ? "" : margin))
        @prefix = nil
      end
    end
  end
end
