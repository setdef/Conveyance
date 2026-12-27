# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Scope
      TYPES = %w[class struct union interface].freeze

      private_constant :TYPES

      attr_reader :name

      def initialize(kind, name, source)
        @kind = kind
        @name = name
        @source = source
      end

      def type? = TYPES.include?(@kind)

      def namespace? = @kind == "namespace"

      def local? = @name.include?("anonymous_namespace{") || (type? && !@source.nil?)

      def to_s = (type? || namespace?) ? "#{@name}::" : ""

      def signature(definition, file)
        name = Name.new(scope: to_s, word: definition["name"], file:)
        Signature.new(name:, types: definition.types, qualifiers: definition.traits.qualifiers)
      end
    end
  end
end
