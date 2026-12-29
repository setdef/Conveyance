# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Reach
      def initialize(settings)
        @deep = settings.switch("RECURSIVE").on?
        # On one of the systems that a project is for, capitals don't count.
        @patterns = settings.patterns("FILE_PATTERNS", fold: true)
      end

      def deep? = @deep

      def ways(file, starts) = starts.map { |start| Way.new(file, start) }.select { |way| find?(file, way) }

      private def find?(file, way)
        return false if way.none?

        # Doxygen reads a file that is listed whatever the patterns say.
        way.listed? || (@patterns.pass?(file) && (deep? || way.direct?))
      end
    end
  end
end
