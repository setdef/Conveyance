# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Linkage
      # What a file can define that another one declares.
      SHARED = %w[function variable friend].freeze

      private_constant :SHARED

      def initialize(definition, scope, source)
        @traits = definition.traits
        @scope = scope
        @kept = Constancy.new(definition["type"], @traits, source)
        @word = definition["name"]
      end

      def local? = @scope.local? || !SHARED.include?(@traits.kind) || (free? && alone?)

      def unshared? = free? && (@traits.on?("inline") || @kept.kept?)

      private def free? = !@scope.type?

      private def alone? = @traits.on?("static") || "#{@scope}#{@word}" == "main"
    end
  end
end
