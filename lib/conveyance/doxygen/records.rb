# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Records
      attr_reader :macros, :members, :compounds

      def initialize(found, catalog)
        pages = found.map { |compound, members| Page.of(compound, members, catalog) }
        @macros = Macros.new(found.values.flatten)
        @compounds = Compounds.new(found: pages.map(&:compound))
        @members = Members.new(found: Joining.new(pages.flat_map(&:members)).found)
      end

      def marks
        functions = members.found
        Marks.new(compounds.found + functions + functions.map { |joined| Parameters.new(joined:) })
      end

      def things = members.things + compounds.things
    end
  end
end
