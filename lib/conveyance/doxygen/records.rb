# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Records
      attr_reader :macros, :compounds, :members

      def initialize(found, catalog)
        pages = found.map { |compound, members| Page.of(compound, members, catalog) }
        @macros = Macros.new(found.values.flatten)
        @compounds = pages.map(&:compound)
        @members = Joining.new(pages.flat_map { |page| page.members(catalog) }).found
      end
    end
  end
end
