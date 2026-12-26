# frozen_string_literal: true

module Conveyance
  class JavaScript
    class NodeProgram < Data.define(:search_path, :name)
      def self.installed = new(search_path: ENV.fetch("PATH", ""), name: "node#{RbConfig::CONFIG['EXEEXT']}")

      def path
        # The system would also look in the current folder, for an empty entry or on
        # Windows, and a program there can be the project's.
        folders = search_path.split(File::PATH_SEPARATOR).select { |folder| File.absolute_path?(folder) }
        folders.map { |folder| File.join(folder, name) }.find { |file| File.file?(file) && File.executable?(file) } || raise(Unready, "jsdoc comments are read with Node.js, and there is no #{name} on your PATH. Install Node.js from https://nodejs.org/")
      end
    end
  end
end
