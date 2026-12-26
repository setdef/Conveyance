# frozen_string_literal: true

module Conveyance
  class Ruby
    class Survey
      def initialize(sources, manner)
        @sources = sources
        @manner = manner
        @files = Files.new(sources, manner)
      end

      def reading
        declarations = @files.declarations
        found = @files.comments
        comments = found.map(&:to_comment)
        homes = Homes.new(left_out: @files.left_out, declarations:)
        lost = homes.lost(comments)
        objections = found.flat_map(&:problems) + lost.map { |comment| homes.problem(comment) }
        Reading.new(comments: comments - lost, declarations:, problems: objections.empty? ? ProgramProof.new(@sources, comments).problems : objections, misreading: @manner.misreading(found))
      end
    end
  end
end
