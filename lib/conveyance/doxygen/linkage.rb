# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Linkage
      # What a file that needs it has to have for itself. Anything else can be declared, also
      # what Doxygen has another word for, such as a slot.
      REPEATED = %w[define typedef enum].freeze

      private_constant :REPEATED

      def initialize(definition, scope, source)
        @traits = definition.traits
        @scope = scope
        @kept = Constancy.new(definition["type"], @traits, source)
        @word = definition["name"]
      end

      def local? = @scope.local? || REPEATED.include?(@traits.kind) || (free? && alone?)

      def unshared? = free? && (@traits.on?("inline") || @kept.kept?)

      private def free? = !@scope.type?

      private def alone? = @traits.on?("static") || "#{@scope}#{@word}" == "main"
    end
  end
end
