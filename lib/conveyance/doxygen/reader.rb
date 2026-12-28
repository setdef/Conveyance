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
        @surveys[sources.to_a] ||= read(CodeProject.new(sources))
      end

      private def read(project)
        files = project.files
        Survey.new(files, @press.compounds(files.copies, project.settings))
      end
    end
  end
end
