# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Reader
      def initialize(press)
        @press = press
        @surveys = {} #: Hash[Array[[String, String]], Survey]
      end

      def survey(sources)
        # Doxygen takes most of the time of a run, which asks more than once in a row about
        # the same files. A survey of a big project takes a gigabyte, so only the last stays.
        files = sources.to_a
        @surveys = { files => @surveys.fetch(files) { read(CodeProject.new(sources)) } }
        @surveys.fetch(files)
      end

      private def read(project)
        files = project.files
        Survey.new(files, @press.compounds(files.copies, project.settings))
      end
    end
  end
end
