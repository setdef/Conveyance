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
        return if @written.below(comment).unit_test.macro? && !comment.elsewhere?

        member = @members.of(comment)
        return MemberComment.new(comment, member, @written).destination(@records.macros) if member

        compound = @compounds.of(comment)
        compound ? on_compound(compound, home) : on_nothing(comment)
      end

      private def on_nothing(comment)
        StrayComment.new(code: @written.below(comment)).destination unless comment.sections.hidden
      end

      private def on_compound(compound, home)
        # The comment of a type in a header is there already, and that of one in a source file
        # is of no use elsewhere.
        name = compound.name
        NamespaceComment.new(name, home.nearest(@records.headers(name), &:itself), @written).destination if compound.namespace?
      end
    end
  end
end
