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

      private def address(name) = Address.new(name:, declarations: declarations.select { |declaration| declaration.names.include?(name) })
    end
  end
end
