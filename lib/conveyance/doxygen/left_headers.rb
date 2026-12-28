# frozen_string_literal: true

module Conveyance
  class Doxygen
    class LeftHeaders < Data.define(:root, :file)
      def offer_to(texts)
        # A comment that only such a header declares stays without a problem.
        headers.each { |path| offer(path, texts) }
      end

      private def offer(path, texts)
        texts.offer(ProjectFile.new(root:, file: path)) do |alone|
          # A header that can't be taken apart stays as an empty one, so it declares nothing
          # and its source files still belong to it. Gathering puts its text in the place of
          # the empty one when it can.
          texts[path] = ""
          CodeProject.new(alone).files
        end
      end

      private def headers = paths.select { |path| path.match?(SourcePath::HEADER) && File.file?(File.join(root, path)) }

      private def paths = [file, *Dir.glob("#{GivenFolder.literally(file)}/**/*", base: root)]
    end
  end
end
