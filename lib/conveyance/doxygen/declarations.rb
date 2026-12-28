# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Declarations
      def initialize(destinations, things)
        @things = things
        names = destinations.flat_map { |destination| destination.statements.product([destination.name]) }.uniq.group_by(&:first)
        @found = names.to_h { |statement, pairs| [statement, declaration(statement, pairs.map(&:last))] }
      end

      def to_a = @found.values

      def objections(comment, statements) = @found.fetch_values(*statements).flat_map { |declaration| declaration.objections(comment) }

      private def declaration(statement, names)
        comments = names.flat_map { |name| @things.comments(name) }.uniq
        Declaration.new(statement:, names:, comments: comments.select { |comment| comment.file == statement.file })
      end
    end
  end
end
