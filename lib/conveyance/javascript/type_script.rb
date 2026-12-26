# frozen_string_literal: true

module Conveyance
  class JavaScript
    class TypeScript < Data.define(:root)
      FOLDER = "node_modules/typescript"

      private_constant :FOLDER

      def path
        found = release
        raise Unready, "#{found} is in the project's node_modules folder, and Conveyance can't use that version. #{Release::ADVICE}" unless found.readable?

        File.join(root, FOLDER)
      end

      private def release
        Release.new(version: JSON.parse(ProjectFile.new(root:, file: "#{FOLDER}/package.json").text).fetch("version"))
      rescue FileError
        # A link that leads out of the project raises it, too.
        raise Unready, "there is no TypeScript in the project's node_modules folder, and Conveyance can't use one in another place yet. #{Release::ADVICE}"
      end
    end
  end
end
