# frozen_string_literal: true

module Conveyance
  class Ruby
    class LastLabels < Data.define(:tokens, :list)
      def keep
        lost = labels.drop(list.items.flat_map(&:label).size)
        list.push(::RDoc::Markup::ListItem.new(lost)) if lost.any?
        list
      end

      private def labels
        # The labels of a list are below each other, and a list in it starts further in.
        start = tokens.fetch(0)[2]
        tokens.filter_map { |type, text, column| text if type == list.type && column == start }
      end
    end
  end
end
