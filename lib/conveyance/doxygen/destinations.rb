# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Destinations
      def initialize(records, written)
        @records = records
        @members = records.members
        @compounds = records.compounds
        @written = written
      end

      def of(comment, home)
        return Nowhere.unread if comment.unread

        code = @written.below(comment)
        return if code.unit_test.macro? && !comment.elsewhere?

        member = @members.of(comment)
        return MemberComment.new(comment, member, code).destination(@records.macros, @written) if member

        compound = @compounds.of(comment)
        compound ? on_compound(compound, home) : on_nothing(comment, code)
      end

      private def on_nothing(comment, code)
        StrayComment.new(code:).destination unless comment.sections.hidden
      end

      private def on_compound(compound, home)
        # No header opens a type or a file as a namespace, so a comment on one stays. That of a
        # type in a header is there already, and that of one in a source file is of no use
        # elsewhere.
        name = compound.name
        NamespaceComment.new(name, home.nearest(@records.headers(name), &:itself), @written).destination
      end
    end
  end
end
