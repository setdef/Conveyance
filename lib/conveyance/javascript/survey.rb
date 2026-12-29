# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Survey
      def initialize(answers)
        # A .js file and a .jsx file can have one declaration file between them.
        @pairs = answers.group_by(&:home).values.map { |alike| Pair.new(alike) }
      end

      def documentation = Documentation.new(declarations:, subjects: @pairs.flat_map(&:subjects))

      def reading
        Reading.new(comments: @pairs.flat_map(&:findings).flat_map(&:comments), declarations:, problems: @pairs.flat_map(&:problems))
      end

      private def declarations = @pairs.flat_map(&:declarations)
    end
  end
end
