# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MarkIndex
      def initialize(members)
        @members = members.flat_map { |member| member.marks.map { |mark, _half| [mark, member] } }.group_by(&:first)
      end

      def member(comment)
        # Doxygen also gives a comment to what it takes for a declaration of the same.
        found = @members.fetch(comment.mark, []).map(&:last)
        found.find { |member| member.from?(comment.place.file) } || found.first
      end
    end
  end
end
