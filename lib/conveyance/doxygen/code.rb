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
        @statements = {}
        @in_call = false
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
        alone = @draft.open_call.ends_above?(code)
        @copy.end_call if alone || @in_call
        @in_call = false
        finish(@branches.blocks) if alone
      end

      def nameless?(text) = NextCode.new(text:, started: !@draft.blank?).nameless?

      def call_above(code)
        record(@branches.blocks).tap { @draft.split } if @draft.open_call.takes?(code)
      end

      def finish(blocks)
        # A comment behind the statement is still a part of it.
        @in_call = @draft.open_call.goes_on?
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
