# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Records
      attr_reader :macros

      def initialize(found, catalog)
        pages = found.map { |compound, members| Page.of(compound, members, catalog) }
        @macros = Macros.new(found.values.flatten)
        @compounds = pages.map(&:compound)
        @members = Joining.new(pages.flat_map { |page| page.members(catalog) }).found
      end

      def members = Marks.new(@members)

      def compounds = Marks.new(@compounds)

      def headers(namespace) = @compounds.filter_map { |compound| compound.opening(namespace) }

      def things = @members.map(&:to_thing) + @compounds.select(&:place).group_by(&:name).map { |name, records| Thing.new(name:, records:) }
    end
  end
end
