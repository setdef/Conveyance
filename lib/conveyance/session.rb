# frozen_string_literal: true

module Conveyance
  class Session < Data.define(:console, :kinds, :current)
    def kind(label) = kinds.find { |kind| kind.label == label } || raise(KeyError, "no kind #{label}")

    def kind_among(labels)
      among = named(labels)
      raise Unready, "one run can't move #{among.map(&:label).join(' and ')} together yet. Give one of them after the command" if among.size > 1

      among.fetch(0)
    end

    def layouts(labels) = Layouts.new(layouts: named(labels).map(&:layout))

    def project_folder(given) = ProjectFolder.at(given, from: current)

    def path_to(folder) = folder.path_from(current)

    def report(folder, quiet:) = Report.new(listing: Listing.new(console:, from: path_to(folder)), quiet:)

    def progress(quiet:) = Progress.new(console:, delay: Delay.new(seconds: 1), shown: !quiet)

    def explaining(folder)
      yield
    rescue FileError => error
      raise Unready, error.first_from(path_to(folder))
    end

    def refuse(message)
      console.say("conveyance: #{message}")
      ExitStatus::PROBLEM
    end

    private def named(labels) = labels.empty? ? kinds : labels.map { |label| kind(label) }
  end
end
