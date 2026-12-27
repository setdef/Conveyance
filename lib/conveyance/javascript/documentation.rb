# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Documentation
      def initialize(declarations:, subjects:)
        @declarations = declarations
        @implementation = ImplementationComments.new(subjects)
      end

      def entries = @declarations.flat_map { |declaration| entries_of(declaration) }.to_h

      # One for each name that the implementation has, since two things can share a
      # declaration and not a comment.
      private def entries_of(declaration)
        properties = declaration.properties
        implemented = properties.select { |names| @implementation.has?(names) }
        (implemented.empty? ? properties.take(1) : implemented).map { |names| [names.first, declaration.entry(@implementation.texts(names))] }
      end
    end
  end
end
