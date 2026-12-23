# frozen_string_literal: true

module Conveyance
  class Path < Data.define(:file)
    def from(folder) = (folder == ".") ? self : with(file: File.join(folder, file))

    def to_s = file
  end
end
