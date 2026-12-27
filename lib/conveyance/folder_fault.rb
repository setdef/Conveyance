# frozen_string_literal: true

module Conveyance
  class FolderFault < Data.define(:path)
    def message
      return "#{path.inspect} isn't a path from the project's root. Name a folder in the project" if path.empty? || Pathname(path).absolute?

      "#{path} leads out of the project. Name a folder in it" if path.match?(%r{\A\.\.(/|\z)})
    end
  end
end
