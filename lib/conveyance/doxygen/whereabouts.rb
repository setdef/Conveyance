# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Whereabouts
      PARTS = { "file" => "line", "bodyfile" => "bodystart", "declfile" => "declline" }.freeze

      private_constant :PARTS

      attr_reader :place, :body

      def initialize(location, catalog)
        @place, @body, @declaration = PARTS.map { |file, line| catalog.place(location[file], location[line]) }
      end

      def declared
        # Of a constant in a class, Doxygen has the body's line with the name of another file.
        [place, @declaration].compact.select { |spot| spot.file.match?(SourcePath::HEADER) }
      end

      def source
        file = place&.file
        file if file&.match?(SourcePath::SOURCE)
      end
    end
  end
end
