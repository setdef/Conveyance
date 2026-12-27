# frozen_string_literal: true

module Conveyance
  class GivenFolder < Location
    def self.literally(path) = path.gsub(/[\\\[\]{}*?]/) { |mark| "\\#{mark}" }

    def expect_inside
      wrong = FolderFault.new(path: file).message
      raise FileError.about(Settings::FILE, wrong) if wrong

      return unless File.directory?(full)

      confined("a folder")
      expect_spelled(Dir.glob(self.class.literally(file), base: root))
    end

    def expect_spelled(found)
      raise FileError.about(file, "not spelled as the folder is. Write its name as it is on disk") unless found == [file]
    end
  end
end
