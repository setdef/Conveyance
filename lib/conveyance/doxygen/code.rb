# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Code
      attr_reader :copy, :draft, :statements, :header

      def initialize(lines, header:)
        @header = header
        @copy = Copy.new
        @draft = Draft.new(lines, 0)
        @statements = {}
      end

      def add(part)
        @draft.add(part)
        @copy.add(part.to_s)
      end

      def block(piece) = Block.new(piece:, heading: @draft.heading, header:)

      def finish(blocks)
        # Nobody asks what is in the body of a function, or in a table.
        type = blocks.type
        @statements[@draft.statement(type)] = type unless blocks.own?
        @draft = @draft.next
      end
    end
  end
end
