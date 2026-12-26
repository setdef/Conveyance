# frozen_string_literal: true

module Conveyance
  class JavaScript
    class TypeScript < Data.define(:root)
      FOLDER = "node_modules/typescript"

      # Those with the JavaScript API that reader.cjs uses.
      VERSIONS = Gem::Requirement.new(">= 4.9", "< 7.a")

      ADVICE = "Conveyance reads jsdoc comments with TypeScript 4.9 to 6.0. Install it there: npm install --save-dev typescript@6"

      private_constant :FOLDER, :VERSIONS, :ADVICE

      def path
        installed = version
        raise Unready, "TypeScript #{installed} is in the project's node_modules folder, and Conveyance can't use that version yet. #{ADVICE}" unless VERSIONS.satisfied_by?(Gem::Version.new(installed))

        File.join(root, FOLDER, "lib", "typescript.js")
      end

      private def version
        JSON.parse(ProjectFile.new(root:, file: "#{FOLDER}/package.json").text).fetch("version")
      rescue FileError
        # A link that leads out of the project raises it, too.
        raise Unready, "there is no TypeScript in the project's node_modules folder, and Conveyance can't use one in another place yet. #{ADVICE}"
      end
    end
  end
end
