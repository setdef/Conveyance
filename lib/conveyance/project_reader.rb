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
      @paths.expect_inside(folders)
      trees = folders.map { |file| Tree.new(root: @root, file:) }
      alone, others = @matches.files(patterns).partition { |file| @left.include?(file) }
      gathering = gather(trees + others.map { |file| file_at(file) })
      (alone & @matches.files(declaring)).each { |file| gathering.offer(file_at(file), &) }
      gathering.sources
    end

    def read_tree(kind)
      @paths.expect_inside([])
      gather([kind.new(root: @root, file: ".")]).sources
    end

    private def gather(locations)
      gathering = Gathering.new(@left)
      FileError.gather(locations) { |location| location.read_into(gathering) }
      gathering
    end

    private def file_at(file) = ProjectFile.new(root: @root, file:)
  end
end
