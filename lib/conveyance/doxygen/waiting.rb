# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Waiting
      attr_reader :found

      def initialize(copy)
        @copy = copy
        # Each with its piece in the copy.
        @waiting = []
        @found = []
      end

      def add(comment, piece)
        @waiting << [comment, piece]
        # One behind code is on what is in front of it.
        code_follows if comment.behind?
      end

      def code_follows
        @waiting.each do |comment, piece|
          @found << comment
          @copy.mark(piece, comment.in_copy) unless comment.unread
        end
        @waiting.clear
      end

      def include_follows = @waiting.clear
    end
  end
end
