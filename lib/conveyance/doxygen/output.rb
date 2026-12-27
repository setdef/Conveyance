# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Output < Data.define(:folder)
      def compounds
        pages = Pages.new
        files.each { |file| pages.read(File.binread(File.join(folder, file))) }
        pages.found
      end

      private def files = Dir.glob("*.xml", base: folder)
    end
  end
end
