# frozen_string_literal: true

require "fileutils"

module Moves
  # A project to move the comments of, as the text of each file by its path.
  # +kind+ says which comments, and how, as on the command line. +stopped+ holds
  # the comments that were taken out of it, since a run stopped at them. +home+ is the
  # folder that it has to be in, when it needs one, and +origin+ the Origin of the
  # comments that a move has to put back, when it has one.
  Project = Data.define(:name, :files, :kind, :language, :stopped, :home, :origin) do
    def initialize(name:, files:, kind:, language:, stopped: [], home: nil, origin: nil) = super

    # What a message calls it.
    def to_s = [name, *kind].join(" ")

    # Puts the files in +folder+, in place of what is there.
    def write(folder)
      FileUtils.rm_rf(folder)
      FileUtils.mkdir_p(folder)
      files.each do |path, text|
        file = File.join(folder, path)
        FileUtils.mkdir_p(File.dirname(file))
        File.binwrite(file, text)
      end
    end

    # What the files say in +folder+ now.
    def read(folder)
      files.to_h { |path, text| [path, File.binread(File.join(folder, path)).force_encoding(text.encoding)] }
    end

    # The project without the comments at +places+, which are paths and lines.
    def without(places)
      kept = files.merge(places.group_by(&:path).to_h { |path, at| [path, language.without_comments(files.fetch(path), at.map(&:line))] })
      with(files: kept, stopped: stopped + places)
    end
  end
end
