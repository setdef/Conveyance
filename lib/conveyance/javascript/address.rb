# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Address < Data.define(:name, :declarations)
      def known? = declarations.any?

      def explained = []

      def objections = declarations.flat_map(&:objections)

      def free?(texts) = (declarations.map(&:text) - ["", *texts]).empty?
    end
  end
end
