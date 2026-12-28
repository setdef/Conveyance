# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Thing < Data.define(:name, :records)
      def place = records.filter_map(&:place).fetch(0)

      def marks = records.flat_map(&:marks).uniq
    end
  end
end
