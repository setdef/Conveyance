# frozen_string_literal: true

module Conveyance
  class Ruby
    class CommentParts < Data.define(:text, :code_directives, :directives)
      BLANK_END = /\A(?:[ \t]*\#[ \t]*\n)+|(?:[ \t]*\#[ \t]*\n)+\z/

      private_constant :BLANK_END

      def height = text.lines.size

      def hidden = code_directives.rest.gsub(ToolSection::ALL).to_a

      def printed = code_directives.rest.gsub(ToolSection::ALL, "")

      def tools = printed.gsub(directives).to_a

      def documentation = printed.gsub(directives, "")

      def moving
        # A directive that stays can leave a line with only a `#` at an end.
        [*code_directives, *tools].empty? ? documentation : documentation.gsub(BLANK_END, "")
      end

      def markings(comment) = RdocMarkings.new(RbsComment.of(moving).text, comment)
    end
  end
end
