# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Homes
      def initialize(paths)
        headers = paths.map { |path| SourcePath.new(path:) }
        @headers = headers.group_by(&:stem)
        @ending = headers.first&.ending || ".h"
      end

      def of(path)
        source = SourcePath.new(path:)
        alike = @headers.fetch(source.stem) { return NewHome.new(header: "#{path.delete_suffix(source.ending)}#{@ending}") }
        Home.new(headers: alike.group_by { |header| header.distance(source) }.min.last.map(&:path))
      end
    end
  end
end
