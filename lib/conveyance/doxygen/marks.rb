# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Marks
      def initialize(things)
        @things = things.flat_map { |thing| thing.marks.to_set(&:first).map { |mark| [mark, thing] } }.group_by(&:first)
      end

      def thing(comment)
        # Doxygen also gives a comment to what it takes for a declaration of the same.
        marked = @things.fetch(comment.mark, []).map(&:last)
        marked.find { |thing| thing.in?(comment.file) } || marked.first
      end
    end
  end
end
