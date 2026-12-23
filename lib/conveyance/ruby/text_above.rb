# frozen_string_literal: true

module Conveyance
  class Ruby
    class TextAbove < Data.define(:lines)
      # What says nothing about the code below it.
      SILENT = /#{Directives::PRIVATE}|:markup:.*/

      private_constant :SILENT

      def exposed? = ::RDoc::Encoding.remove_magic_comment(nearest).gsub(SILENT, "").match?(/\w/)

      # Of a comment from `=begin` to `=end`, the last line is enough.
      private def nearest
        above = lines.reverse.drop_while { |line| line.strip.empty? }
        above.take_while { |line| line.lstrip.start_with?("#", "=end") }.reverse.join
      end
    end
  end
end
