# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Namespaces
      def initialize(compounds)
        @compounds = compounds
      end

      def documented_by(mark) = @compounds.find { |compound| compound.scope.namespace? && compound.marks.any? { |found, _half| found == mark } }

      def headers(namespace, homes)
        opening = @compounds.select { |compound| compound.opens?(namespace) }.filter_map(&:file).grep(SourcePath::HEADER)
        at_home = opening & homes
        at_home.empty? ? opening : at_home
      end
    end
  end
end
