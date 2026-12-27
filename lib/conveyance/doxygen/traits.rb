# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Traits < Data.define(:attributes)
      def kind = attributes["kind"]

      def on?(trait) = attributes[trait] == "yes"

      def qualifiers = attributes.values_at("const", "refqual")
    end
  end
end
