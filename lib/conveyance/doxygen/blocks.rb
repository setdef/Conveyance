# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Blocks < Data.define(:open)
      def into(block) = with(open: [*open, block])

      def outermost = open.first

      def type = open.last&.type

      def own? = open.any?(&:own?)

      def pieces_since(other) = (open - other.open).map(&:piece)
    end
  end
end
