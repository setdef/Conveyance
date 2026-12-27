# frozen_string_literal: true

module Conveyance
  class Overwrite
    def initialize(root:, revisions:)
      @changes = revisions.map { |revision| Change.new(file: ProjectFile.new(root:, file: revision.file), text: revision.after, since: revision.before) }
    end

    def call
      # Every file is compared and drafted before the first is replaced, so that
      # a change an editor saved meanwhile, or a file that can't be written,
      # stops the whole move.
      @changes.each(&:expect)
      FileError.gather(@changes, &:prepare)
      @changes.each do |change|
        change.make
        yield change.path
      end
    ensure
      @changes.each(&:discard)
    end
  end
end
