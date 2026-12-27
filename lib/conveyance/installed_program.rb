# frozen_string_literal: true

module Conveyance
  class InstalledProgram < Data.define(:search_path, :name)
    def self.named(name) = new(search_path: ENV.fetch("PATH", ""), name: "#{name}#{RbConfig::CONFIG['EXEEXT']}")

    def path
      # The system would also look in the current folder, for an empty entry or on
      # Windows, and a program there can be the project's.
      folders = search_path.split(File::PATH_SEPARATOR).select { |folder| File.absolute_path?(folder) }
      folders.map { |folder| File.join(folder, name) }.find { |file| File.file?(file) && File.executable?(file) } || raise(Unready, absence)
    end
  end
end
