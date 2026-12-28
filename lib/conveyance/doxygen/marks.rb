# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Marks
      def initialize(found)
        @found = found.flat_map { |one| one.marks.map { |mark, _half| [mark, one] } }.group_by(&:first).transform_values { |pairs| pairs.map(&:last) }
      end

      def of(comment) = @found.fetch(comment.mark) { [StrayComment.new(comment:)] }
    end
  end
end
