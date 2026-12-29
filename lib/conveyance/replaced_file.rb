# frozen_string_literal: true

module Conveyance
  class ReplacedFile < ProjectFile
    def expect(read)
      raise FileError.about(file, "changed after Conveyance read it. Check the change") unless text == read
    end

    def draft = Draft.new(path:)

    def fill(draft, text) = explaining { draft.fill(text) }

    def replace(draft, since:)
      # Compared again, since writing the drafts and the files before this one
      # took time.
      expect(since)
      explaining { draft.move_into_place }
    end
  end
end
