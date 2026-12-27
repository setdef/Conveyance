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
      gathering.sources
    end

    def read_tree(kind)
      @paths.expect_inside
      gather([kind.new(root: @root, file: ".")]).sources
    end

    private def gather(locations)
      gathering = Gathering.new(@left)
      FileError.gather(locations) { |location| location.read_into(gathering) }
      gathering
    end
  end
end
