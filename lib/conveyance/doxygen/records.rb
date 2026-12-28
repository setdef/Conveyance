# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Records
      attr_reader :macros, :compounds

      def initialize(found, catalog)
        pages = found.map { |compound, members| Page.of(compound, members, catalog) }
        @macros = Macros.new(found.values.flatten)
        @compounds = pages.map(&:compound)
        @members = pages.flat_map { |page| page.members(catalog) }
      end

      def things = Joining.new(@members).things + @compounds.select(&:place).group_by(&:name).map { |name, records| Thing.new(name:, records:) }
    end
  end
end
