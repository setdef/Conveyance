# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Compound
      attr_reader :scope, :place, :file, :marks

      def initialize(definition, catalog)
        name = definition["compoundname"]
        whereabouts = Whereabouts.new(definition.location, catalog)
        @place = whereabouts.place
        @scope = Scope.new(definition.traits.kind, name, whereabouts.source)
        @file = catalog.path(name)
        @marks = definition.marks
        @namespaces = definition.namespaces
      end

      def name = Name.new(word: @scope.name)

      def opens?(namespace) = @namespaces.include?(namespace.scope.name)
    end
  end
end
