# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Whereabouts
      PARTS = { "file" => "line", "bodyfile" => "bodystart", "declfile" => "declline" }.freeze

      private_constant :PARTS

      attr_reader :place, :body, :declared, :source

      def initialize(location, catalog)
        @place, @body, declaration = PARTS.map { |file, line| catalog.place(location[file], location[line]) }
        @declared, elsewhere = [place, body, declaration].compact.uniq.partition { |spot| spot.file.match?(SourcePath::HEADER) }
        @source = elsewhere.first&.file
      end
    end
  end
end
