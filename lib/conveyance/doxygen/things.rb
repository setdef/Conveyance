# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Things
      def initialize(records, comments)
        things = records.things
        @records = records
        @comments = comments.to_h { |comment| [comment.mark, comment] }
        # A member comes before a compound with its name.
        @named = things.reverse.to_h { |thing| [thing.name, thing] }
        @marks = Marks.new(things)
      end

      def entries = @named.transform_values { |thing| Entry.new(place: thing.place, text: documented(thing).text) }

      def comments(name) = documented(@named.fetch(name)).comments

      def macros = @records.macros

      def headers(namespace) = @records.compounds.filter_map { |compound| compound.opening(namespace) }

      def documented_by(comment) = @marks.thing(comment)

      private def documented(thing) = Documented.new(thing.marks, @comments)
    end
  end
end
