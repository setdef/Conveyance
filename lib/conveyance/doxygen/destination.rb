# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Destination < Data.define(:name, :statements)
      def lost? = false

      def counted = true

      def objections(comment, home, declarations) = Objections.new(comment:).to_a + declarations.objections(comment, home.nearest(statements, &:file))
    end
  end
end
