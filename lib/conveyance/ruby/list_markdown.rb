# frozen_string_literal: true

module Conveyance
  class Ruby
    class ListMarkdown < InlineMarkdown
      LABELED = %i[LABEL NOTE].freeze

      private_constant :LABELED

      def start_accepting
        super
        @res = SpacedText.new
      end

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
        mark = labeled? ? Term.mark_all(@prefix.to_s) : list_item.label || @prefix
        @prefix = "#{above}#{mark.to_s.lstrip}"
      end

      private def labeled? = LABELED.include?(@list_type.last)

      private def margin = " " * @indent
    end
  end
end
