# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Destinations
      def initialize(records, written)
        @records = records
        @marks = records.marks
        @written = written
      end

      def of(comment, home)
        return Nowhere.unread if comment.surroundings.unread

        code = @written.below(comment)
        return if code.unit_test.macro? && !comment.elsewhere?

        headers = HeaderView.new(records: @records, written: @written, home:)
        # Doxygen can show it on what only this file can use too, which has no place for it.
        @marks.of(comment).filter_map { |thing| thing.destination(comment, code, headers) }.first
      end
    end
  end
end
