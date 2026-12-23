# frozen_string_literal: true

module Conveyance
  class Ruby
    class Code < Data.define(:text)
      # RDoc drops a backslash in front of one of these, even in code.
      DROPPED = /\\(?=[\\<*+_`])/

      # A line can't start with what starts a block, since code has no escapes.
      BREAK = /(?<=[!-~])#{LineEnds::SPACE}(?=[!-~])(?![\d#>+*:|\[=-])/

      # As many as RDoc knows, without the three that start a block of code.
      FENCES = %w[` `` ```` `````].freeze

      private_constant :DROPPED, :BREAK, :FENCES

      def to_s = [fence, padding, lines.gsub(DROPPED, "\\\\\\\\"), padding, fence].join

      private def lines = text.gsub(BREAK, "\n").tr(LineEnds::SPACE, " ").delete(LineEnds::JOINT)

      private def fence = (FENCES - text.scan(/`+/)).first

      private def padding = text[/\A`|`\z/] && " "
    end
  end
end
