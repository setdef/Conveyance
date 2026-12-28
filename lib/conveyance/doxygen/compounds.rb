# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Compounds < Data.define(:found)
      def marks = Marks.new(found)

      def headers(namespace) = found.filter_map { |compound| compound.opening(namespace) }

      def things = found.select(&:place).group_by(&:name).map { |name, records| Thing.new(name:, records:) }
    end
  end
end
