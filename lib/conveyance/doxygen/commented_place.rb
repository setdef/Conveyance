# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CommentedPlace
      def initialize(code)
        @copy = code.copy
        @branches = code.branches
        @sections = Sections.new(snippet: false, hidden: false)
      end

      def off? = @branches.off?

      def pass(text)
        @sections = @sections.behind(text)
      end

      def enter(section, piece)
        return if @branches.blank?

        @sections = @sections.into(section)
        @copy.mark(piece, "/** \\#{section} */")
      end

      def surroundings = Surroundings.new(nesting: @branches.here, sections: @sections, unread: @branches.blank?)
    end
  end
end
