# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Address < Data.define(:name, :declarations)
      def known? = declarations.any?

      def objections = overloads + declarations.flat_map(&:objections)

      private def overloads
        places = declarations.flat_map { |declaration| [" and ", declaration.place] }.drop(1)
        (places.size > 1) ? [["is declared more than once, at ", *places, ". Move its comment by hand onto the one that it documents"]] : []
      end
    end
  end
end
