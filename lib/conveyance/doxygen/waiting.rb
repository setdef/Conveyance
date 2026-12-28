# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Waiting
      attr_reader :found, :last_line

      def initialize(code)
        @code = code
        # Each with its piece in the copy.
        @waiting = {} #: Hash[DocComment, Integer]
        @waiting.compare_by_identity
        @found = {} #: Hash[DocComment, Statement?]
        @found.compare_by_identity
        @last_line = 0
      end

      def add(comment, piece)
        @last_line = comment.last_line
        return unless comment.needed?

        @waiting[comment] = piece
        # One behind code is on what is in front of it.
        settle("") if comment.behind?
      end

      def code_follows(text)
        @code.end_call(text)
        settle(text) if @waiting.any?
      end

      def include_follows = @waiting.clear

      private def settle(text)
        call = @code.call_above(text)
        named = !@code.nameless?(text)
        @waiting.each do |comment, piece|
          @found[comment] = call
          @code.copy.mark(piece, comment.in_copy) if named && !comment.unread
        end
        @waiting.clear
      end
    end
  end
end
