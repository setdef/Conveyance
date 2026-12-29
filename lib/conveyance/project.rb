# frozen_string_literal: true

module Conveyance
  class Project
    attr_reader :root

    def initialize(root, leave:, left_out: [])
      @root = root
      @leave = leave
      @reader = ProjectReader.new(root, LeftAlone.new(leave, root:, left_out:))
    end

    def without(left_out) = Project.new(root, leave: @leave, left_out:)

    def left = @reader.left

    def read(*patterns, folders:, declaring:, &) = @reader.read(patterns, folders:, declaring:, &)

    def read_tree(kind) = @reader.read_tree(kind)

    def write(revisions, &) = Overwrite.new(root: @root, revisions:).call(&)
  end
end
