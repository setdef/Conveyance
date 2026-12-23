# frozen_string_literal: true

module Conveyance
  class Overwrite
    def initialize(root:, texts:, read:)
      @changes = texts.map { |file, text| Change.new(file: ProjectFile.new(root:, file:), text:, since: read[file]) }
    end

    def call
      # Every file is compared before the first is written, so that a change an
      # editor saved meanwhile stops the whole move.
      @changes.each(&:expect)
      @changes.each do |change|
        change.make
        yield change.path
      end
    end
  end
end
