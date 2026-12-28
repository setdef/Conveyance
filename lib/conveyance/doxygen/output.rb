# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Output < Data.define(:folder)
      def compounds
        pages = Pages.new
        files.each { |file| pages.read(File.binread(File.join(folder, file))) }
        pages.found
      end

      private def files
        # The index has nothing that the pages don't have, and is a seventh of it all.
        Dir.glob("*.xml", base: folder) - ["index.xml"]
      end
    end
  end
end
