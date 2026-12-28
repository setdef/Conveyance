# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Page < Data.define(:compound, :definitions)
      def self.of(definition, definitions, catalog) = new(compound: Compound.new(definition, catalog), definitions:)

      def members(catalog) = definitions.map { |definition| Member.new(definition, compound.scope, Whereabouts.new(definition.location, catalog)) }
    end
  end
end
