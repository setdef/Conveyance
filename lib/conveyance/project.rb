# frozen_string_literal: true

module Conveyance
  class Project
    def initialize(root)
      @root = root
    end

    def read(*patterns)
      files = patterns.flat_map { |pattern| Dir.glob(pattern, base: @root) }.reject { |file| File.directory?(File.join(@root, file)) }
      Sources.new(files.to_h { |file| [file, file_at(file).text] })
    end

    def write(texts) = texts.each { |file, text| file_at(file).replace(text) }

    private def file_at(file) = ProjectFile.new(root: @root, file:)
  end
end
