# frozen_string_literal: true

module Conveyance
  class Doxygen
    class NamespaceComment < Data.define(:name, :openings)
      def destination
        return Nowhere.shared(name) if openings.uniq(&:file).size > 1

        Destination.new(name:, statements: openings.take(1)) if openings.any?
      end
    end
  end
end
