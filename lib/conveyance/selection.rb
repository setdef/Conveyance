# frozen_string_literal: true

module Conveyance
  class Selection
    def initialize(paths, root:, from:)
      @root = Pathname(root)
      @named = paths.to_set { |path| NamedPath.new(given: path, from:).identity }
    end

    def include?(file) = @root.join(file).ascend.any? { |path| @named.include?(FileIdentity.of(path)) }

    def to_s = " that --only names"
  end
end
