# frozen_string_literal: true

module Conveyance
  class Project
    def initialize(root)
      @root = root
    end

    def read(*patterns, folders: [])
      # A pattern that starts in a folder outside the project would list its files.
      FileError.gather(folders) { |file| GivenFolder.new(root: @root, file:).expect_inside }
      gather(folders.map { |file| Tree.new(root: @root, file:) } + files(patterns))
    end

    def read_tree(kind) = gather([kind.new(root: @root, file: ".")])

    def write(texts, read, &) = Overwrite.new(root: @root, texts:, read:).call(&)

    private def gather(locations)
      texts = {} #: Hash[String, String]
      FileError.gather(locations) { |location| location.read_into(texts) }
      Sources.new(texts)
    end

    private def files(patterns)
      found = patterns.flat_map { |pattern| Dir.glob(pattern, base: @root) }.uniq
      found.reject { |file| File.directory?(File.join(@root, file)) }.map { |file| file_at(file) }
    end

    private def file_at(file) = ProjectFile.new(root: @root, file:)
  end
end
