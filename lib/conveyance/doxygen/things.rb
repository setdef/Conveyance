# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Things
      def initialize(records, comments)
        members = records.members
        compounds = records.compounds
        @records = records
        @comments = comments.to_h { |comment| [comment.mark, comment] }
        @members = by_mark(members)
        @compounds = by_mark(compounds)
        @named = [*members.map(&:to_thing), *compounds.select(&:place).group_by(&:name).map { |name, records| Thing.new(name:, records:) }].to_h { |thing| [thing.name, thing] }
      end

      def entries = @named.transform_values { |thing| Entry.new(place: thing.place, text: documented(thing).text) }

      def comments(name) = documented(@named.fetch(name)).comments

      def macros = @records.macros

      def headers(namespace) = @records.compounds.filter_map { |compound| compound.opening(namespace) }

      def member(comment) = @members[comment.mark]

      def compound(comment) = @compounds[comment.mark]

      private def by_mark(found) = found.flat_map { |one| one.marks.map { |mark, _half| [mark, one] } }.to_h

      private def documented(thing) = Documented.new(thing.marks, @comments)
    end
  end
end
