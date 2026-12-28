# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Destinations
      def initialize(records, written)
        @records = records
        @members = records.members.marks
        @compounds = records.compounds.marks
        @written = written
      end

      def of(comment, home)
        return Nowhere.unread if comment.unread

        code = @written.below(comment)
        return if code.unit_test.macro? && !comment.elsewhere?

        headers = HeaderView.new(records: @records, written: @written, home:)
        member = @members.of(comment)
        return MemberComment.new(comment, member, code).destination(headers) if member

        compound = @compounds.of(comment)
        return headers.opening(compound.name) if compound

        StrayComment.new(code:).destination(home) unless comment.sections.hidden
      end
    end
  end
end
