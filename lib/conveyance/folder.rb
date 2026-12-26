# frozen_string_literal: true

module Conveyance
  class Folder < Location
    def make
      explaining { Dir.mkdir(full) unless File.directory?(full) }
      confined("a folder")
    end
  end
end
