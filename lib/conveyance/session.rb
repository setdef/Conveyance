# frozen_string_literal: true

module Conveyance
  class Session < Data.define(:console, :kinds, :current, :prompt)
    def project_folder(given) = ProjectFolder.at(given, from: current)

    def path_to(folder) = folder.path_from(current)

    def selection(paths, folder) = paths.empty? ? WholeProject.new : Selection.new(paths, root: folder.path, from: current)

    def listing(folder) = Listing.new(console:, from: path_to(folder))

    def report(folder, quiet:, selection:)
      (quiet ? QuietReport : Report).new(listing(folder), selection:)
    end

    def progress(quiet:) = Progress.new(console:, shown: !quiet)

    def explaining(folder)
      yield
    rescue FileError => error
      raise Unready, error.first_from(path_to(folder))
    end

    def refuse(message)
      console.say("conveyance: #{message}")
      ExitStatus::PROBLEM
    end
  end
end
