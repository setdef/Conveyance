# frozen_string_literal: true

module Conveyance
  class Doxygen
    class LeftHeaders < Data.define(:root, :file)
      def offer_to(texts)
        # A comment that only such a header declares stays without a problem.
        headers.each { |path| texts.offer(ProjectFile.new(root:, file: path)) }
      end

      private def headers = paths.select { |path| path.match?(SourcePath::HEADER) && File.file?(File.join(root, path)) }

      private def paths = [file, *Dir.glob("#{GivenFolder.literally(file)}/**/*", base: root)]
    end
  end
end
