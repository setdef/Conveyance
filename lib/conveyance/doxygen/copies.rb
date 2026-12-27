# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Copies
      attr_reader :catalog

      def initialize(originals, vocabulary)
        @catalog = Catalog.new(originals.keys)
        @copies = @catalog.files.each_with_index.to_h { |(name, path), number| [name, Copy.new(path, originals.fetch(path), number, vocabulary)] }
        FileError.gather(@copies.values) { |copy| copy.unclosed&.above(copy.documentation) }
      end

      def comments = @copies.values.flat_map(&:comments)

      def texts = @copies.transform_values(&:to_s)
    end
  end
end
