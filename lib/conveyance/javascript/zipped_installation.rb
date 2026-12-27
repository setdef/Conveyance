# frozen_string_literal: true

module Conveyance
  class JavaScript
    class ZippedInstallation < Data.define(:folder)
      def exist? = File.readable?(archive)

      def facts
        confirm(Release.in(folder.read("package.json")))
        { folder: folder.path, library: folder.read("lib/typescript.js"), programs: {} }
      end

      private def confirm(release)
        release.confirm(archive)
        raise Unready, "Yarn keeps #{release} in #{archive}, and it can't run from a zip file. Run yarn unplug --all typescript" if release.native?
      end

      private def archive = folder.archive
    end
  end
end
