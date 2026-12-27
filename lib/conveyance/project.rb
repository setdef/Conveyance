# frozen_string_literal: true

module Conveyance
  class Project
    def initialize(root, leave: [])
      @root = root
      @reader = ProjectReader.new(root, LeftAlone.new(leave, root:))
    end

    def left = @reader.left

    def read(*patterns, folders: [], declaring: [], &) = @reader.read(patterns, folders:, declaring:, &)

    def read_tree(kind) = @reader.read_tree(kind)

    def write(revisions, &) = Overwrite.new(root: @root, revisions:).call(&)
  end
end
