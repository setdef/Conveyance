# frozen_string_literal: true

module Conveyance
  class Project
    def initialize(root)
      @root = root
    end

    def read(*patterns)
      files = patterns.flat_map { |pattern| Dir.glob(pattern, base: @root) }.reject { |file| File.directory?(File.join(@root, file)) }
      texts = {} #: Hash[String, String]
      FileError.gather(files) { |file| texts[file] = file_at(file).text }
      Sources.new(texts)
    end

    def write(texts, read, &) = Overwrite.new(root: @root, texts:, read:).call(&)

    private def file_at(file) = ProjectFile.new(root: @root, file:)
  end
end
