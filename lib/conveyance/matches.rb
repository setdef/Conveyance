# frozen_string_literal: true

module Conveyance
  class Matches < Data.define(:root)
    def files(patterns)
      # Patterns overlap, as for folders inside one another, and each file is
      # to be read once.
      found = Dir.glob(patterns, base: root).uniq
      found.reject { |file| File.directory?(File.join(root, file)) }.map { |file| ProjectFile.new(root:, file:) }
    end
  end
end
