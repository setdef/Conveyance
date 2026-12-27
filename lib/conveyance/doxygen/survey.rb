# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Survey
      def initialize(texts, comments, census)
        names = NameIndex.new(census.members)
        @inquiry = Inquiry.new(census, names, Files.new(texts))
        @comments = comments
        @documentation = Documentation.new(census.things(names), names, comments)
      end

      def entries = @documentation.entries

      def reading = Findings.new(movable.filter_map { |comment| @inquiry.finding(comment) }, @documentation).reading

      private def movable = @comments.select { |comment| comment.place.file.match?(SourcePath::SOURCE) }
    end
  end
end
