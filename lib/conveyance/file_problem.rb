# frozen_string_literal: true

module Conveyance
  class FileProblem < Data.define(:path, :message)
    def to_s = line_from(".")

    def line_from(folder) = "#{path.from(folder)}: #{message}"
  end
end
