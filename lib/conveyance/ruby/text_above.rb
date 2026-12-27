# frozen_string_literal: true

module Conveyance
  class Ruby
    class TextAbove < Data.define(:lines)
      # What says nothing about the code below it.
      SILENT = /^[ \t]*\#-{2,}\n (?:.*\n)*? (?:[ \t]*\#\+\+\n | \z) | :markup:.*/x

      ABOVE_THE_CODE = /#{Directives::TOP}\z/

      private_constant :SILENT, :ABOVE_THE_CODE

      def parts_of(comment) = CommentParts.new(text: comment, code_directives: CodeDirectives.new(comment, about_code), directives:)

      def exposed? = nearest.gsub(SILENT, "").match?(/\w/)

      private def directives = lines.join.match?(ABOVE_THE_CODE) ? Directives::AT_THE_TOP : Directives::TOOL

      # RDoc takes the markup of all the comments in a file from the first.
      private def about_code = lines.join.strip.empty? ? [*CodeDirectives::SHOWING, "markup"] : CodeDirectives::SHOWING
      # Of a comment from `=begin` to `=end`, the last line is enough.
      private def nearest
        above = lines.reverse.drop_while { |line| line.strip.empty? }
        above.take_while { |line| line.lstrip.start_with?("#", "=end") }.reverse.join
      end
    end
  end
end
