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

      def end_call(blocks, code)
        return unless @draft.open_call.ends_above?(code)

        @copy.end_call
        finish(blocks)
      end

      def call_above(blocks, code)
        record(blocks).tap { @draft.split } if @draft.open_call.takes?(code)
      end

      def finish(blocks)
        @copy.end_call if @draft.open_call.goes_on?
        # Nobody asks what is in the body of a function, or in a table.
        record(blocks) unless blocks.own?
        @draft = @draft.next
      end

      private def record(blocks)
        type = blocks.type
        @draft.statement(type).tap { |statement| @statements[statement] = type }
      end
    end
  end
end
