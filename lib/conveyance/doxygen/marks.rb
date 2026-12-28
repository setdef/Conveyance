# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Marks
      def initialize(found)
        @found = found.flat_map { |one| one.marks.map { |mark, _half| [mark, one] } }.to_h
      end

      def of(comment) = @found.fetch(comment.mark, nil)
    end
  end
end
