# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Census
      attr_reader :compounds, :members, :macros

      def initialize(pages, catalog)
        found = pages.transform_keys { |definition| Compound.new(definition, catalog) }
        @compounds = found.keys
        @definitions = [*pages.keys, *pages.values.flatten]
        @macros = Macros.new(@definitions)
        @members = found.flat_map do |compound, definitions|
          definitions.map { |definition| Member.new(definition, compound.scope, Whereabouts.new(definition.location, catalog)) }
        end
      end

      def marks = @definitions.flat_map(&:marks).to_set(&:first)

      def things(names) = @compounds.select(&:place).group_by(&:name).merge(@members.group_by { |member| names.name(member) })
    end
  end
end
