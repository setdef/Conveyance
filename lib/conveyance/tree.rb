# frozen_string_literal: true

module Conveyance
  class Tree < Location
    def read_into(_texts)
      # A tree holds no text of its own to add.
      check
    end

    def check
      # Dir.glob passes over a folder it can't list, and a link to a folder,
      # without a word.
      confined("a folder")
      FileError.gather(names) { |name| with(file: File.join(file, name)).check_entry }
    end

    protected def check_entry
      entry = explaining { File.lstat(full) }
      return check if entry.directory?

      confined("a folder") if entry.symlink? && File.directory?(full)
    end

    private def names = explaining { Dir.children(full) }.reject { |name| name.start_with?(".") }
  end
end
