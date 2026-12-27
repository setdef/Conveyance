# frozen_string_literal: true

module Conveyance
  class Doxygen
    class MarkIndex
      def initialize(members)
        pairs = members.flat_map { |member| member.marks.product([member]) }
        @members = pairs.group_by { |(mark, _half), _member| mark }
      end

      def member(comment)
        file = comment.place.file
        @members.fetch(comment.mark, []).map(&:last).min_by { |member| member.strangeness(file) }
      end
    end
  end
end
