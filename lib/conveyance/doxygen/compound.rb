# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Compound
      attr_reader :scope, :place

      def initialize(definition, catalog)
        whereabouts = Whereabouts.new(definition.location, catalog)
        name = definition["compoundname"]
        @definition = definition
        @place = whereabouts.place
        @scope = Scope.new(kind: definition.kind, name:, source: whereabouts.source)
        @file = catalog.path(name)
      end

      def name = Name.new(word: @scope.name)

      def marks = @definition.marks

      def from?(_file) = false

      def declared = []

      def local? = !namespace?

      def kept? = true

      def namespace? = @scope.namespace?

      def opening(name) = (@file if @definition.namespaces.include?(name) && @file.to_s.match?(SourcePath::HEADER))
    end
  end
end
