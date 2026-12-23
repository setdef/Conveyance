# frozen_string_literal: true

module Conveyance
  class Project
    def initialize(root)
      @root = root
    end

    def read(*patterns, folders: [])
      texts = {} #: Hash[String, String]
      FileError.gather(folders.map { |folder| tree_at(folder) } + files(patterns)) { |location| location.read_into(texts) }
      Sources.new(texts)
    end

    def write(texts, read, &) = Overwrite.new(root: @root, texts:, read:).call(&)

    private def files(patterns)
      found = patterns.flat_map { |pattern| Dir.glob(pattern, base: @root) }
      found.reject { |file| File.directory?(File.join(@root, file)) }.map { |file| file_at(file) }
    end

    private def file_at(file) = ProjectFile.new(root: @root, file:)

    private def tree_at(file) = Tree.new(root: @root, file:)
  end
end
