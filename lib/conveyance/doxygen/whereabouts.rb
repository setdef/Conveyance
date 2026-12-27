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
        @source = location.values_at(*PARTS.keys).filter_map { |name| catalog.path(name.to_s) }.grep(SourcePath::SOURCE).first
      end
    end
  end
end
