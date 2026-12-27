# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Home < Data.define(:declarations)
      def addresses(names)
        found = names.map { |name| address(name) }
        # One of the names that lead to a declaration is enough.
        known = found.select(&:known?).uniq(&:declarations)
        known.empty? ? found.take(1) : known
      end

      def declares?(names) = names.any? { |name| address(name).known? }

      def titles(names) = addresses(names).flat_map(&:declarations).map { |declaration| declaration.names.fetch(0) }

      private def address(name)
        named = declarations.select { |declaration| declaration.names.include?(name) }
        ((named.size > 1) ? Overload : Address).new(name:, declarations: named)
      end
    end
  end
end
