# frozen_string_literal: true

module Conveyance
  class Doxygen
    class Output < Data.define(:folder)
      # They list what the other pages have.
      LISTS = %w[index.xml Doxyfile.xml].freeze

      private_constant :LISTS

      def compounds
        pages = Pages.new
        files.each { |file| pages.read(File.read(File.join(folder, file), encoding: Encoding::UTF_8)) }
        pages.found
      end

      private def files = Dir.glob("*.xml", base: folder).sort - LISTS
    end
  end
end
