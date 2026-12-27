# frozen_string_literal: true

module Conveyance
  class Selection
    def initialize(paths, root:, from:)
      @root = Pathname(root)
      @named = PathSet.new(paths.map { |path| NamedPath.new(given: path, from:).identity })
    end

    def include?(file) = @named.cover?(@root.join(file))

    def to_s = " that --only names"
  end
end
