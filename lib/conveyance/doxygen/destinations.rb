# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Destinations
      def initialize(things, written)
        @things = things
        @written = written
      end

      def of(comment, home)
        return Nowhere.unread if comment.unread

        member = @things.member(comment)
        return MemberComment.new(comment, member, @written).destination(@things.macros) if member

        compound = @things.compound(comment)
        compound ? on_compound(compound, home) : on_nothing(comment)
      end

      private def on_nothing(comment)
        StrayComment.new(code: @written.below(comment)).destination unless comment.sections.hidden
      end

      private def on_compound(compound, home)
        # The comment of a type in a header is there already, and that of one in a source file
        # is of no use elsewhere.
        name = compound.name
        NamespaceComment.new(name, home.nearest(@things.headers(name), &:itself), @written).destination if compound.namespace?
      end
    end
  end
end
