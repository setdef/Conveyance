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
        return Nowhere.unread if comment.unread

        code = @written.below(comment)
        return if code.unit_test.macro? && !comment.elsewhere?

        headers = HeaderView.new(records: @records, written: @written, home:)
        thing = @marks.of(comment)
        return thing.destination(comment, code, headers) if thing

        StrayComment.new(code:).destination(home) unless comment.sections.hidden
      end
    end
  end
end
