# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Home
      def initialize(declarations)
        @foreign = declarations.select(&:foreign)
        @declarations = Declarations.new(declarations)
      end

      def called(names) = names.map { |name| @declarations.has?(name) ? name : name.plain }

      def addresses(names)
        found = names.map { |name| address(name) }
        # One of the names that lead to a declaration is enough.
        known = found.select(&:known?).uniq(&:declarations)
        known.empty? ? found.take(1).map { |address| elsewhere(address) } : known
      end

      def declares?(names) = names.any? { |name| @declarations.has?(name) }

      def titles(names) = names.flat_map { |name| @declarations.named(name) }.map { |declaration| declaration.names.fetch(0) }

      private def elsewhere(address)
        owners = @foreign.select { |declaration| address.name.in?(declaration.names) }
        owners.empty? ? address : Elsewhere.new(name: address.name, declarations: owners)
      end

      private def address(name)
        named = @declarations.named(name)
        ((named.size > 1) ? Overload : Address).new(name:, declarations: named)
      end
    end
  end
end
