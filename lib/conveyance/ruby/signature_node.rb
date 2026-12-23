# frozen_string_literal: true

module Conveyance
  class Ruby
    class SignatureNode
      def initialize(node)
        @node = node
        # A comment goes above the annotations.
        @start = [*node.annotations, node].filter_map(&:location).fetch(0)
      end

      def declaration(file, names)
        Declaration.new(place: Place.new(file:, line: @start.start_line), names:, margin: " " * @start.start_column, comment: @node.comment&.string.to_s)
      end
    end
  end
end
