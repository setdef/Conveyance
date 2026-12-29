# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Input
      attr_reader :exclusion

      def initialize(settings)
        listed = settings.doxyfile.paths("INPUT").any?
        # Without INPUT, Doxygen reads the folder that it runs in.
        @paths = listed ? settings.paths("INPUT") : [settings.start.folder]
        @reach = Reach.new(settings)
        # Without INPUT and RECURSIVE, nobody has said where the files are.
        @known = settings.known?("INPUT", "RECURSIVE", "FILE_PATTERNS") && (listed || @reach.deep?)
        @exclusion = Exclusion.new(settings)
      end

      def read?(file, names)
        @known && @reach.ways(file, exclusion.paths).empty? && names.any? { |name| start?(name) }
      end

      private def start?(name) = @reach.ways(name, @paths).any? { |way| way.free?(exclusion) }
    end
  end
end
