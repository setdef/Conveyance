# frozen_string_literal: true

module Conveyance
  class Ruby
    class Markdown < InlineMarkdown
      LABELED = %i[LABEL NOTE].freeze

      private_constant :LABELED

      def self.of(comment)
        text = comment.text
        case comment.format
        when "markdown" then text
        when "rdoc" then from(MarkupParser.parse(text))
        else from(comment.parse)
        end
      end

      def self.from(document) = document.accept(new).rstrip

      def start_accepting
        super
        @res = SpacedText.new
      end

      def accept_verbatim(_verbatim)
        @res.apart
        super
      end

      def accept_block_quote(_block_quote)
        @res.apart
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
        mark = list_item.label
        @prefix = "#{above}#{mark}" if mark && !labeled?
      end

      def use_prefix
        # The first block of an item goes on the line of its mark.
        @res.apart unless @prefix
        super
      end

      def wrap(text)
        @res.apart unless @prefix
        # RDoc doesn't take the margin off the lines of an item that has a label.
        @res << Paragraph.new(text:).to_markdown(mark: @prefix || margin, margin: labeled? ? "" : margin)
        @prefix = nil
      end

      private def labeled? = LABELED.include?(@list_type.last)

      private def margin = " " * @indent
    end
  end
end
