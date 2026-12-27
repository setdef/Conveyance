# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CommentRun
      attr_reader :piece

      def initialize(file_number)
        @file_number = file_number
      end

      def take(span, piece, circumstances)
        line = CommentLine.new(span)
        above = @comment
        return @comment = above.with(line, circumstances) if above && line.below?(above)

        @piece = piece
        @comment = DocComment.new(span, Mark.new(number: "#{@file_number}n#{piece}"), circumstances)
      end
    end
  end
end
