# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Homes
      def initialize(paths)
        @headers = paths.map { |path| SourcePath.new(path:) }
        @ending = @headers.first&.ending || ".h"
      end

      def of(path)
        source = SourcePath.new(path:)
        stem = source.stem
        nearest = @headers.select { |header| header.stem == stem }.group_by { |header| header.distance(source) }.min_by(&:first)
        nearest ? nearest.fetch(1).map(&:path) : ["#{path.delete_suffix(source.ending)}#{@ending}"]
      end
    end
  end
end
