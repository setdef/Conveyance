# frozen_string_literal: true

module Conveyance
  class Tree < Folder
    def read_into(texts)
      # Dir.glob passes over a folder it can't list, and a link to a folder,
      # without a word.
      names.each { |name| with(file: path_of(name)).read_entry_into(texts) }
    rescue FileError => error
      texts.miss(error)
    end

    protected def read_entry_into(texts)
      return pass_over_into(texts) if texts.leaves?(file)
      return read_into(texts) if explaining { File.lstat(full) }.directory?

      # Only a link can be a folder here.
      File.directory?(full) ? confined("a folder") : read_file_into(texts)
    rescue FileError => error
      texts.miss(error)
    end

    private def pass_over_into(_texts)
      # Nothing that is left alone is read here.
    end

    private def read_file_into(_texts)
      # The patterns of a Layout find the files.
    end

    private def names = explaining { Dir.children(full) }.reject { |name| name.start_with?(".") || InstalledFolder.new(root:, path: path_of(name), signs:).installed? }

    private def signs = []

    private def path_of(name) = Pathname(file).join(name).to_s
  end
end
