# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CodeProject
      def initialize(sources)
        @sources = sources
        @dialect = Dialect.new(Doxyfile.in(sources))
      end

      def settings = @dialect.settings

      def files
        # A disk gives the files in any order, and the messages are the same with this one.
        texts = @sources.to_h.select { |path, _text| path.match?(SourcePath::CODE) }.sort.to_h
        Files.new(texts, @dialect.vocabulary)
      end
    end
  end
end
