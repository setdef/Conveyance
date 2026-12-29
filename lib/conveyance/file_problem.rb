# frozen_string_literal: true

module Conveyance
  class FileProblem < Data.define(:spot, :message)
    def file = spot.file

    def told_by(given)
      word = given[file]
      word ? with(spot: Path.new(file: Settings::FILE), message: "#{word} has #{spot}: #{message}") : self
    end

    def to_s = line_from(".")

    def line_from(folder) = "#{spot.from(folder)}: #{message}"
  end
end
