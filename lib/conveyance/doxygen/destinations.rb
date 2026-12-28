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

        thing = @things.documented_by(comment)
        return on_nothing(comment) unless thing

        record = thing.record(comment.file)
        return if record.local?

        record.namespace? ? on_namespace(thing.name, home) : MemberComment.new(comment, thing, @written).destination(@things.macros)
      end

      private def on_nothing(comment)
        StrayComment.new(code: @written.below(comment)).destination unless comment.sections.hidden
      end

      private def on_namespace(name, home) = NamespaceComment.new(name, home.nearest(@things.headers(name.word), &:itself), @written).destination
    end
  end
end
