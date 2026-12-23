# frozen_string_literal: true

module Conveyance
  class Ruby
    class Code < Data.define(:text)
      # RDoc drops a backslash in front of one of these, even in code.
      DROPPED = /\\(?=[\\<*+_`])/

      private_constant :DROPPED

      def to_s = [fence, padding, text.gsub(DROPPED, "\\\\\\\\"), padding, fence].join.tr(" ", Paragraph::UNBROKEN)

      private def fence = "#{text.scan(/`+/).max}`"

      private def padding = text[/\A`|`\z/] && " "
    end
  end
end
