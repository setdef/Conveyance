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
        comments = found.map(&:to_comment)
        problems = found.flat_map(&:problems) + comments.flat_map { |comment| homes.problems(comment) }
        Reading.new(comments: comments.filter_map { |comment| homes.take(comment) }, declarations:, problems:)
      end
    end
  end
end
