# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Installation < Data.define(:folder, :programs)
      def exist? = File.readable?(manifest)

      def facts
        Release.in(File.read(manifest)).confirm(folder)
        { folder:, library: nil, programs: }
      end

      private def manifest = File.join(folder, "package.json")
    end
  end
end
