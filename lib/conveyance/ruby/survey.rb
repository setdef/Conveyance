# frozen_string_literal: true

module Conveyance
  class Ruby
    class Survey
      def initialize(sources, manner, folders)
        @files = Files.new(sources, manner)
        @folders = folders
      end

      def reading
        declarations = @files.declarations
        found = @files.comments(@folders)
        homes = Homes.new(left_out: @files.left_out, declared: Declarations.new(declarations))
        lost, comments = found.map(&:to_comment).partition { |comment| homes.lost?(comment) }
        problems = found.flat_map(&:problems) + lost.map { |comment| homes.problem(comment) }
        Reading.new(comments:, declarations:, problems:)
      end
    end
  end
end
