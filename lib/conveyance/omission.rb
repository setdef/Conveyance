# frozen_string_literal: true

module Conveyance
  class Omission < Data.define(:files, :settings)
    def none? = files.empty?

    def line_from(folder)
      place = Path.new(file: settings).from(folder)
      return "1 file with a doc comment stays as it is, since it's left out in #{place}" if files.one?

      "#{files.size} files with doc comments stay as they are, since they're left out in #{place}"
    end
  end
end
