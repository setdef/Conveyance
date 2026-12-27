# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DeclarationList
      def initialize(aims, documentation)
        @comments = HeaderComments.new(documentation:)
        @statements = aims.group_by(&:name).transform_values { |alike| alike.flat_map(&:statements).uniq }
        @names = @statements.flat_map { |name, statements| statements.product([name]) }.group_by(&:first).transform_values { |pairs| pairs.map(&:last) }
        @found = @names.to_h { |statement, names| [statement, declaration(statement, names)] }
      end

      def to_a = @found.values

      def at(statements) = @found.fetch_values(*statements)

      private def declaration(statement, names)
        Declaration.new(statement:, names:, comments: names.flat_map { |name| @comments.on(statement, name, @statements.fetch(name)) }.uniq)
      end
    end
  end
end
