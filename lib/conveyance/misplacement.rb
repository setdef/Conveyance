# frozen_string_literal: true

module Conveyance
  class Misplacement < Data.define(:folder, :layouts)
    def to_s
      return "there is no folder #{folder}" unless folder.exist?

      "#{folder} isn't a project's root, which has #{Settings::FILE}, or #{layouts}. Go to the root, or give it with -C"
    end
  end
end
