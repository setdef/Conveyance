# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Linkage < Data.define(:definition, :scope, :source)
      # What a file that needs it has to have for itself. Anything else can be declared, also
      # what Doxygen has another word for, such as a slot.
      REPEATED = %w[define typedef enum].freeze

      private_constant :REPEATED

      def local? = scope.local? || REPEATED.include?(definition.kind) || (free? && alone?)

      def kept? = free? && (definition.on?("inline") || Constancy.new(definition:, source:).kept?)

      private def free? = !scope.type?

      private def alone? = definition.on?("static") || "#{scope}#{definition['name']}" == "main"
    end
  end
end
