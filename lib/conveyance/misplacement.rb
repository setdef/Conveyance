# frozen_string_literal: true

module Conveyance
  class Misplacement < Data.define(:folder, :given, :current)
    def to_s
      return "there is no folder #{name}" unless folder.exist?

      "#{name} isn't a project's root, which has #{folder.layout}. #{remedy}"
    end

    private def name = (given == ".") ? "the current folder" : given

    # Conveyance never picks a folder itself, so it gives the command that does.
    private def remedy
      found = folder.enclosing_root
      return "Choose one with -C" unless found

      "To work on the project above it, run #{CommandText.new(folder: found.path_from(current))}"
    end
  end
end
