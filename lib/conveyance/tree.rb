# frozen_string_literal: true

module Conveyance
  class Tree < Folder
    def read_into(texts)
      # Dir.glob passes over a folder it can't list, and a link to a folder,
      # without a word.
      confined("a folder")
      FileError.gather(names) { |name| with(file: Pathname(file).join(name).to_s).read_entry_into(texts) }
    end

    protected def read_entry_into(texts)
      return if texts.leaves?(file)
      return read_into(texts) if explaining { File.lstat(full) }.directory?

      # Only a link can be a folder here.
      File.directory?(full) ? confined("a folder") : read_file_into(texts)
    end

    private def read_file_into(_texts)
      # The patterns of a Layout find the files.
    end

    private def names = explaining { Dir.children(full) }.reject { |name| name.start_with?(".") }
  end
end
