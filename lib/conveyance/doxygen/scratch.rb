# frozen_string_literal: true

require "tmpdir"

module Conveyance
  class Doxygen
    class Scratch < Data.define(:root)
      def open
        # The dot keeps the folder of a killed run out of the project's patterns, and Git
        # passes over it.
        Dir.mktmpdir(".conveyance", root) do |folder|
          File.binwrite(File.join(folder, ".gitignore"), "*\n")
          yield Workplace.new(folder)
        end
      rescue SystemCallError => error
        raise Unready, "Doxygen reads a copy of the project's files, for which Conveyance makes a folder in the project while it runs, and that failed: #{SystemCallError.new(nil, error.errno).message}. Fix that"
      end
    end
  end
end
