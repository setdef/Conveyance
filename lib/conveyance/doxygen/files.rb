# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Files
      attr_reader :headers

      def initialize(texts)
        @texts = texts
        @headers = texts.keys.grep(SourcePath::HEADER)
        @statements = {}
      end

      def statements(path) = @statements[path] ||= Statements.new(path, @texts.fetch(path))

      def at(place, word) = statements(place.file).of(place, word)

      def like(pattern, paths) = paths.flat_map { |path| statements(path).like(pattern) }

      def mention(word) = like(Pattern.new(word).declaration, @headers.select { |path| @texts.fetch(path).include?(word) }).first&.place
    end
  end
end
