# frozen_string_literal: true

module Conveyance
  class Matches < Data.define(:root)
    def files(patterns)
      found = patterns.flat_map { |pattern| Dir.glob(pattern, base: root) }.uniq
      found.reject { |file| File.directory?(File.join(root, file)) }
    end
  end
end
