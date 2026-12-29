# frozen_string_literal: true

module Conveyance
  class Doxygen
    class CodeProject
      def initialize(sources)
        @texts = sources.to_h
        @dialect = Dialect.new(Doxyfile.in(@texts))
      end

      def settings = @dialect.settings

      def files
        # A disk gives the files in any order, and the messages are the same with this one.
        code = @texts.keys.grep(SourcePath::CODE).sort
        Files.new(@texts.slice(*code), @dialect.vocabulary)
      end
    end
  end
end
