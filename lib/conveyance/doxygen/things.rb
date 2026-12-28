# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Things
      def initialize(things, comments)
        @things = things.to_h { |thing| [thing.name, thing] }
        @comments = comments.to_h { |comment| [comment.mark, comment] }
      end

      def entries = @things.transform_values { |thing| Entry.new(place: thing.place, text: documented(thing).text) }

      def comments(name) = documented(@things.fetch(name)).comments

      private def documented(thing) = Documented.new(thing.marks, @comments)
    end
  end
end
