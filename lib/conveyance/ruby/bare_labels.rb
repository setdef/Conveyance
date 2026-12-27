# frozen_string_literal: true

module Conveyance
  class Ruby
    class BareLabels < Data.define(:tokens)
      LABELS = %i[LABEL NOTE].freeze

      private_constant :LABELS

      def with_texts = tokens.each_with_index.flat_map { |token, index| [token, *text_beside(token, index)] }

      private def text_beside(token, index)
        return [] unless LABELS.include?(token.first)

        label = LabelToken.from(token)
        label.bare?(tokens.drop(index + 1)) ? [label.empty_text] : []
      end
    end
  end
end
