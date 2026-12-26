# frozen_string_literal: true

module Conveyance
  class Session < Data.define(:console, :kind, :current)
    def project_folder(given) = ProjectFolder.at(given, from: current, layout: kind.layout)

    def path_to(folder) = folder.path_from(current)

    def report(folder, quiet:) = Report.new(listing: Listing.new(console:, from: path_to(folder)), quiet:)

    def progress(quiet:) = Progress.new(console:, delay: Delay.new(seconds: 1), shown: !quiet)

    def refuse(message)
      console.say("conveyance: #{message}")
      ExitStatus::PROBLEM
    end
  end
end
