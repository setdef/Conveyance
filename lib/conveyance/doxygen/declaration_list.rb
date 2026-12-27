# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DeclarationList
      def initialize(aims, documentation)
        @documentation = documentation
        names = aims.flat_map { |aim| aim.statements.product([aim.name]) }.uniq.group_by(&:first)
        @found = names.to_h { |statement, pairs| [statement, declaration(statement, pairs.map(&:last))] }
      end

      def to_a = @found.values

      def at(statements) = @found.fetch_values(*statements)

      private def declaration(statement, names)
        comments = names.flat_map { |name| @documentation.comments(name) }.uniq
        Declaration.new(statement:, names:, comments: comments.select { |comment| comment.place.file == statement.file })
      end
    end
  end
end
