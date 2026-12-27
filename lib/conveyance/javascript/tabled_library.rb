# frozen_string_literal: true

module Conveyance
  class JavaScript
    class TabledLibrary < Data.define(:user, :package, :programs)
      # The package @typescript/typescript6 has nothing but a reference to this one.
      RENAMED = "@typescript/old"

      private_constant :RENAMED

      def self.of(user, packages)
        typescript = user.used("typescript", packages) or return
        package = typescript.used(RENAMED, packages) || typescript
        new(user:, package:, programs: package.folders(packages))
      end

      def for?(project) = "#{project}/".start_with?("#{user.folder}/")

      def nearness = user.folder.size

      def installation
        folder = package.folder
        zipped = ZippedFolder.at(folder)
        zipped ? ZippedInstallation.new(folder: zipped) : Installation.new(folder:, programs:)
      end
    end
  end
end
