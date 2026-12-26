# frozen_string_literal: true

module Conveyance
  class NewFile < Location
    def expect_none
      raise FileError.about(file, "there already, and Conveyance doesn't change it") if exist?
    end

    def create(text)
      Pathname(file).dirname.descend { Folder.new(root:, file: it.to_s).make }
      put(Draft.new(path: full), text)
    end

    private def put(draft, text)
      explaining { draft.write(text) }
      # Looked again, since a rename replaces a file that is there.
      expect_none
      explaining { draft.move_into_place }
    ensure
      draft.discard
    end
  end
end
