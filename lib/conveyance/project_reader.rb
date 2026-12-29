# frozen_string_literal: true

module Conveyance
  class ProjectReader
    attr_reader :left

    def initialize(root, left)
      @root = root
      @left = left
      @paths = SettingsPaths.new(root:, left:)
      @matches = Matches.new(root:)
    end

    def read(patterns, folders:, declaring:, &)
      @paths.expect_inside(*folders)
      trees = folders.map { |file| Tree.new(root: @root, file:) }
      alone, others = @matches.files(patterns).partition { |location| @left.include?(location.file) }
      gathering = gather(trees + others)
      (alone & @matches.files(declaring)).each { |location| gathering.offer(location, &) }
      gathering.found
    end

    def read_tree(kind)
      @paths.expect_inside
      gather([kind.new(root: @root, file: ".")]).found
    end

    private def gather(locations)
      Gathering.new(@left).tap { |gathering| locations.each { |location| location.read_into(gathering) } }
    end
  end
end
