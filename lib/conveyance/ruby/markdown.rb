# frozen_string_literal: true

module Conveyance
  class Ruby
    class Markdown < InlineMarkdown
      LABELED = %i[LABEL NOTE].freeze

      private_constant :LABELED

      def self.from(document) = document.accept(new).rstrip

      def start_accepting
        super
        @res = SpacedText.new
      end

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

      def accept_list_start(_list)
        # An item that starts with a list has its mark on the same line.
        @prefix || (@list_type.empty? ? @res.start_list : @res.nest)
        super
      end

      def accept_list_end(_list)
        super
        @res.end_list if @list_type.empty?
      end

      def accept_list_item_start(list_item)
        above = @prefix || margin
        super
        mark = labeled? ? terms : list_item.label || @prefix
        @prefix = "#{above}#{mark.to_s.lstrip}"
      end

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
        @res << piece.to_markdown(mark: @prefix || margin, margin: labeled? ? "" : margin)
        @prefix = nil
      end

      private def terms = @prefix.to_s.gsub(/\S.*(?=\n)/) { |term| Term.new(text: term).to_s }

      private def labeled? = LABELED.include?(@list_type.last)

      private def margin = " " * @indent
    end
  end
end
