# frozen_string_literal: true

module Conveyance
  class Ruby
    class MarkupParser < ::RDoc::Markup::Parser
      def parse(parent, column = 0)
        # RDoc parses an item right after it takes the item's mark from the text.
        keep_mark(parent, column) if parent.is_a?(::RDoc::Markup::ListItem)
        parsed = super
        LetteredList.spell_out(parsed.parts)
        parsed
      end

      def build_list(margin)
        tokens = @tokens.dup
        list = super
        LastLabels.new(tokens: tokens.first(tokens.size - @tokens.size), list:).keep
      end

      private def keep_mark(item, column)
        type, mark, start, = @current_token
        item.label ||= ((type == :BULLET) ? mark : "#{mark}.").ljust(column - start)
      end
    end
  end
end
