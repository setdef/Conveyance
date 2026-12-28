# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Whereabouts
      PARTS = { "file" => "line", "bodyfile" => "bodystart", "declfile" => "declline" }.freeze

      private_constant :PARTS

      attr_reader :place, :body, :declared, :source

      def initialize(location, catalog)
        @place, @body, declaration = PARTS.map { |file, line| catalog.place(location[file], location[line]) }
        # Of a constant in a class, Doxygen has the body's line with the name of another file.
        @declared = [place, declaration].compact.select { |spot| spot.file.match?(SourcePath::HEADER) }
        @source = (body || place)&.file&.then { |file| file if file.match?(SourcePath::SOURCE) }
      end
    end
  end
end
