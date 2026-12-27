# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Reader
      def initialize(press)
        @press = press
        @surveys = {}
      end

      def survey(sources)
        # Doxygen takes most of the time of a run, which asks more than once about the same
        # files.
        @surveys[sources.to_a] ||= read(sources.to_h, Dialect.new(Doxyfile.in(sources)))
      end

      private def read(files, dialect)
        # A disk gives the files in any order, and the messages are the same with this one.
        originals = files.select { |path, _text| path.match?(SourcePath::CODE) }.sort.to_h
        copies = Copies.new(originals, dialect.vocabulary)
        census = Census.new(@press.compounds(copies.texts, dialect.settings), copies.catalog)
        Survey.new(originals, copies.comments, census)
      end
    end
  end
end
