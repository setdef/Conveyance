# frozen_string_literal: true

module Conveyance
  class Doxygen
    class SourcePath < Data.define(:path)
      SOURCE = /\.(?:c|cc|cpp|cxx|c\+\+)\z/i

      HEADER = /\.(?:h|hh|hpp|hxx|h\+\+)\z/i

      CODE = Regexp.union(SOURCE, HEADER)

      def c? = ending == ".c"

      def ending = File.extname(path)

      def stem = File.basename(path, ".*")

      def distance(other)
        # Headers are often in a folder of their own, so the names of the folders count, and
        # not how deep they are in one another.
        theirs = folders
        [-(theirs & other.folders).size, theirs.size]
      end

      def folders = File.dirname(path).split("/") - ["."]
    end
  end
end
