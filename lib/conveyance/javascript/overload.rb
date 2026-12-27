# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Overload < Address
      def objections
        places = declarations.flat_map { |declaration| [" and ", declaration.place] }.drop(1)
        [["is declared more than once, at ", *places, ". Move its comment by hand onto the one that it documents"], *super]
      end
    end
  end
end
