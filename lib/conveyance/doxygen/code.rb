# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Code
      attr_reader :pieces

      def initialize(header)
        @header = header
        @pieces = Pieces.new
        @callback = CallbackType.new(@pieces)
        @branches = Branches.new
        @blocks = Blocks.new(header)
      end

      def read? = !@branches.blank?

      def parameters? = @branches.parameters?

      def own? = @blocks.own?(@branches.braces)

      def unclosed = @branches.braces.first&.then { |piece| @pieces.line(piece) }

      def pass(comment) = @pieces.add(" #{Part.new(text: comment).lines}")

      def take(text)
        piece = write(Part.new(text:))
        return unless read? && text.match?(/\S/)

        @branches.take(text, piece)
        @blocks.take(text, piece)
        # The types that a source file defines stay in it, and so do their comments.
        @callback.take(text, piece) if @header
      end

      def direct(text)
        directive = Directive.new(text:)
        @branches.direct(directive) { |piece, changed| @pieces.replace(piece, changed) }
        write(directive)
      end

      private def write(part) = @pieces.add(read? ? part.to_s : part.lines)
    end
  end
end
