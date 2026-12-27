# frozen_string_literal: true

module Conveyance
  class JavaScript
    class TypeScript < Data.define(:surroundings)
      NONE = "there is no TypeScript in the project's node_modules folder, or in one above it. Install the project's packages. #{Release::ADVICE}".freeze

      private_constant :NONE

      def path = (installations.find(&:exist?) || raise(Unready, NONE)).path

      private def installations = surroundings.all("node_modules").map { |folder| Installation.new(folder: File.join(folder, "typescript")) }
    end
  end
end
