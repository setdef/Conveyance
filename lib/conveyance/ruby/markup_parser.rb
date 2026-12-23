# frozen_string_literal: true

module Conveyance
  class Ruby
    class MarkupParser < ::RDoc::Markup::Parser
      def parse(parent, column = 0)
        # RDoc parses an item right after it takes the item's mark from the text.
        parent.label ||= mark_before(column) if parent.is_a?(::RDoc::Markup::ListItem)
        super
      end

      private def mark_before(column)
        type, mark, start, = @current_token
        { BULLET: mark, NUMBER: "#{mark}." }[type]&.ljust(column - start)
      end
    end
  end
end
