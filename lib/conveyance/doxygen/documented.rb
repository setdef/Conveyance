# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Documented
      def initialize(things, known)
        marks = things.flat_map(&:marks).uniq.map(&:first)
        # How many halves of each comment there are.
        @halves = marks.filter_map { |mark| known[mark] }.tally
      end

      def comments = @halves.keys

      def text
        # A comment that loses its brief description, or the rest, reads differently.
        @halves.map { |comment, count| "#{comment.words}#{' (in part)' if count == 1}" }.uniq.sort.join("\n")
      end
    end
  end
end
