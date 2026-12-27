# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Address < Data.define(:name, :declarations)
      def known? = declarations.any?

      def objections = declarations.flat_map(&:objections)

      def free?(text) = (declarations.map(&:text) - ["", text]).empty?
    end
  end
end
