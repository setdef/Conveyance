# frozen_string_literal: true

module Conveyance
  class SettingsPaths < Data.define(:root, :left)
    def expect_inside(*folders)
      given = folders.map { |file| GivenFolder.new(root:, file:) }
      paths = [*given, *left.locations] #: Array[GivenFolder]
      FileError.gather(paths, &:expect_inside)
    end
  end
end
