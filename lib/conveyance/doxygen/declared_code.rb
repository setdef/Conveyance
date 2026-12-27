# frozen_string_literal: true

module Conveyance
  class Doxygen
    class DeclaredCode
      def initialize(files, comment)
        @files = files
        @definition = DefinedCode.new(files, comment)
      end

      def statements(name, places)
        # Doxygen takes a function with one type of callback for a function with another, so
        # those with the parameters of the definition come before the ones at `places`.
        word = name.word
        there = places.map { |place| @files.statements(place.file).of(place, word) }
        beside = @files.like(Pattern.new(word).name, places.map(&:file).uniq)
        [there, beside].map { |statements| @definition.declared_by(statements, word) }.find(&:any?) || there
      end
    end
  end
end
