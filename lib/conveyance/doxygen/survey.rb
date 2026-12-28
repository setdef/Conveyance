# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Survey
      def initialize(files, pages)
        records = Records.new(pages, files.catalog)
        @comments = files.comments
        @things = Things.new(records.things, @comments)
        @homes = Homes.new(files.headers)
        @destinations = Destinations.new(records, WrittenCode.new(files))
      end

      def entries = @things.entries

      def reading = Findings.new(@comments.filter_map { |comment| finding(comment) if comment.file.match?(SourcePath::SOURCE) }, @things).reading

      private def finding(comment)
        home = @homes.of(comment.file)
        @destinations.of(comment, home)&.then { |destination| Finding.new(comment:, home:, destination:) }
      end
    end
  end
end
