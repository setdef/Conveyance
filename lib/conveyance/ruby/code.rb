# frozen_string_literal: true

module Conveyance
  class Ruby
    class Code < Data.define(:text)
      def to_s = [fence, padding, text, padding, fence].join.tr(" ", Paragraph::UNBROKEN)

      private def fence = "`" * (text.scan(/`+/).map(&:size).max.to_i + 1)

      private def padding = text[/\A`|`\z/] && " "
    end
  end
end
