# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DocComments
      def initialize(file_number)
        @run = CommentRun.new(file_number)
        @surroundings = Surroundings.new
        @found = {}
      end

      def pass(text) = @surroundings.pass(text)

      def take(span, piece, **)
        comment = @run.take(span, piece, @surroundings.circumstances(span.text, **))
        @found[@run.piece] = comment
      end

      def about_code(vocabulary) = @found.values.select { |comment| comment.documents?(vocabulary) }

      def read_as(vocabulary) = @found.transform_values { |comment| comment.read_as(vocabulary) }
    end
  end
end
