# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DocComments
      def initialize(file_number)
        @file_number = file_number
        @surroundings = Surroundings.new
        @found = {}
      end

      def pass(text) = @surroundings.pass(text)

      def take(span, piece, **)
        @found[piece] = DocComment.new(span, Mark.new(number: "#{@file_number}n#{piece}"), @surroundings.circumstances(span.text, **))
      end

      def documentation(vocabulary) = @found.values.select { |comment| comment.about_code?(vocabulary) }

      def about_code(vocabulary) = @found.values.select { |comment| comment.documents?(vocabulary) }

      def read_as(vocabulary) = @found.transform_values { |comment| comment.read_as(vocabulary) }
    end
  end
end
