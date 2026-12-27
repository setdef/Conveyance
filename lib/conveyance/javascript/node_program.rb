# frozen_string_literal: true

module Conveyance
  class JavaScript
    class NodeProgram < InstalledProgram
      def self.installed = named("node")

      private def absence = "jsdoc comments are read with Node.js, and there is no #{name} on your PATH. Install Node.js from https://nodejs.org/"
    end
  end
end
