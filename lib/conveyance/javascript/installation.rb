# frozen_string_literal: true

module Conveyance
  class JavaScript
    class Installation < Data.define(:folder)
      def exist? = File.readable?(manifest)

      def path
        raise Unready, "#{release} is in #{folder}, and Conveyance can't use that version. #{Release::ADVICE}" unless release.readable?

        folder
      end

      private def release = Release.new(version: JSON.parse(File.read(manifest)).fetch("version"))

      private def manifest = File.join(folder, "package.json")
    end
  end
end
