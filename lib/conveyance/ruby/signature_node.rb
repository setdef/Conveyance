# frozen_string_literal: true

module Conveyance
  class Ruby
    class SignatureNode
      def initialize(node)
        @node = node
        # A comment goes above the annotations.
        @start = [*node.annotations, node].filter_map(&:location).fetch(0)
      end

      def place(file) = Place.new(file:, line: @start.start_line)

      def margin = " " * @start.start_column

      def comment = @node.comment&.string.to_s
    end
  end
end
