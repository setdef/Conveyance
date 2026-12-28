# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Thing < Data.define(:name, :records)
      def place = records.filter_map(&:place).fetch(0)

      def marks = records.flat_map(&:marks).uniq

      def declared = records.flat_map(&:declared).uniq

      def in?(file) = records.any? { |record| record.from?(file) }

      def record(file) = records.find { |record| record.from?(file) } || records.fetch(0)
    end
  end
end
