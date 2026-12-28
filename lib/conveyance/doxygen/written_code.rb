# frozen_string_literal: true

module Conveyance
  class Doxygen
    class WrittenCode
      def initialize(files)
        @files = files
      end

      def below(comment) = @files.below(comment)

      def statement(place, word) = @files.statements(place.file).of(place.line, word)

      def at(places, word) = places.map { |place| statement(place, word) }

      def like(pattern, paths) = paths.flat_map { |path| @files.statements(path).like(pattern) }

      def mention(word) = @files.headers.filter_map { |path| @files.statements(path).declaration(word) }.first&.place
    end
  end
end
