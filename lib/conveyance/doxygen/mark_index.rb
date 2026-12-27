# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MarkIndex
      def initialize(members)
        @members = members.flat_map { |member| member.marks.map { |mark, _half| [mark, member] } }.to_h
      end

      def member(comment) = @members[comment.mark]
    end
  end
end
