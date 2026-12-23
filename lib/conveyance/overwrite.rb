# frozen_string_literal: true

module Conveyance
  class Overwrite
    def initialize(root:, texts:, read:)
      @files = texts.to_h { |file, text| [ProjectFile.new(root:, file:), [text, read[file]]] }
    end

    def call
      # Every file is compared before the first is written, so that a change an
      # editor saved meanwhile stops the whole move.
      @files.each { |project_file, (_text, read)| project_file.expect(read) }
      @files.each do |project_file, (text, read)|
        project_file.replace(text, since: read)
        yield project_file.file
      end
    end
  end
end
