# frozen_string_literal: true

module Conveyance
  class JavaScript
    class TypeScript < Data.define(:surroundings)
      NONE = "there is no TypeScript in the project's node_modules folder or in one above it, and no .pnp.cjs file there leads to it. Install the project's packages. #{Release::ADVICE}".freeze

      FOLDER = "node_modules/typescript"

      TABLE = ".pnp.cjs"

      private_constant :NONE, :FOLDER, :TABLE

      def facts = (installations.find(&:exist?) || raise(Unready, NONE)).facts

      private def installations = surroundings.all(FOLDER, TABLE).lazy.filter_map { |path| installation(path) }

      private def installation(path) = path.end_with?(FOLDER) ? Installation.new(folder: path, programs: {}) : PlugAndPlay.new(file: path).typescript_of(surroundings.root)
    end
  end
end
