# frozen_string_literal: true

module Conveyance
  class Session < Data.define(:console, :language, :layout, :current)
    def project_folder(given) = ProjectFolder.at(given, from: current, layout:)

    def report(folder, quiet:) = Report.new(listing: Listing.new(console:, from: folder.path_from(current)), quiet:)

    def misplaced(folder, given)
      console.say("conveyance: #{Misplacement.new(folder:, given:, current:)}")
      ExitStatus::PROBLEM
    end
  end
end
