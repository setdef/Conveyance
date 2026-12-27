# frozen_string_literal: true

module Conveyance
  class FileProblem < Data.define(:path, :message)
    def told_by(given)
      word = given[path.file]
      word ? with(path: Path.new(file: Settings::FILE), message: "#{word} has #{path}: #{message}") : self
    end

    def to_s = line_from(".")

    def line_from(folder) = "#{path.from(folder)}: #{message}"
  end
end
