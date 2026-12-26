# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Survey
      def initialize(answers)
        # A .js file and a .jsx file can have one declaration file between them.
        @pairs = answers.group_by(&:home).values.map { |alike| Pair.new(alike) }
      end

      def reading = Reading.new(comments: @pairs.flat_map(&:findings).flat_map(&:comments), declarations: @pairs.flat_map(&:declarations), problems: @pairs.flat_map(&:problems))
    end
  end
end
