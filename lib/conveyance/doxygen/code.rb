# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Code
      attr_reader :copy, :branches, :statements, :header

      def initialize(lines, header:)
        @header = header
        @copy = Copy.new
        @branches = Branches.new(@copy)
        @draft = Draft.new(lines, 0)
        @statements = []
        @call = CallInFront.new(@copy)
      end

      def add(part)
        @draft.add(part)
        @copy.add(part.to_s)
      end

      def span(text) = @draft.last.span(text)

      def split = @draft.split

      def open_line = @branches.blocks.outermost&.then { |brace| @copy.line(brace.piece) }

      def block(piece) = Block.new(piece:, heading: @draft.heading, header:)

      def end_call(code)
        finish(@branches.blocks) if @call.end_above(code, @draft)
      end

      def nameless?(text) = NextCode.new(text:, started: !@draft.blank?).nameless?

      def call_above(code)
        record(@branches.blocks).tap { @draft.split } if @draft.open_call.takes?(code)
      end

      def finish(blocks)
        @call.pass(@draft)
        # Nobody asks what is in the body of a function, or in a table.
        record(blocks) unless blocks.own?
        @draft = @draft.next
      end

      private def record(blocks)
        @draft.statement(blocks.type).tap { |statement| @statements << statement }
      end
    end
  end
end
