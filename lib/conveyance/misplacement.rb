# frozen_string_literal: true

module Conveyance
  class Misplacement < Data.define(:folder, :given)
    def to_s
      return "there is no folder #{name}" unless folder.exist?

      "#{name} isn't a project's root, which has #{Settings::FILE}, or #{folder.layout}. Go to the root, or give it with -C"
    end

    private def name = (given == ".") ? "the current folder" : given
  end
end
