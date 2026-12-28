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

      def name = @scope.name

      def destination(_comment, _code, headers) = headers.opening(name)

      def marks = @definition.marks

      def opening(name) = (@file if @definition.namespaces.include?(name) && @file.to_s.match?(SourcePath::HEADER))
    end
  end
end
