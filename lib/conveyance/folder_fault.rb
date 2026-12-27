# frozen_string_literal: true

module Conveyance
  class FolderFault < Data.define(:path, :noun)
    def message
      return "#{path.inspect} isn't a path from the project's root. Name a #{noun} in the project" if path.empty? || Pathname(path).absolute?

      "#{path} leads out of the project. Name a #{noun} in it" if path.match?(%r{\A\.\.(/|\z)})
    end
  end
end
