# frozen_string_literal: true

module Conveyance
  class Ruby
    class BareLabels < Data.define(:tokens)
      LABELS = %i[LABEL NOTE].freeze

      private_constant :LABELS

      def with_texts = tokens.each_with_index.flat_map { |token, index| [token, text_beside(token, index)].compact }

      private def text_beside(token, index)
        LabelToken.from(token).missing_text(tokens.drop(index + 1)) if LABELS.include?(token.first)
      end
    end
  end
end
