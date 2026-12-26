# frozen_string_literal: true

module Conveyance
  class Report
    ALL_MOVED = "every doc comment is on its declaration"

    private_constant :ALL_MOVED

    def initialize(listing:, quiet:)
      @summary = Summary.new(console: listing.console, quiet:)
      @listing = listing
      @quiet = quiet
    end

    def moved(moves)
      detail(moves)
      @summary.say(moves.empty? ? ALL_MOVED : "moved #{Tally.comments(moves)}")
      ExitStatus::DONE
    end

    def would_move(moves, command, status)
      # The list is why a check fails, so it prints when quiet too.
      return moved(moves) if moves.empty?

      @listing.moves(moves)
      @listing.revealed(moves)
      @summary.say("#{Tally.comments(moves)} would move. To move them, run #{command}")
      status
    end

    def wrote(settings)
      @summary.say("wrote #{Path.new(file: Settings::FILE).from(@listing.from)}:", settings.to_s)
      ExitStatus::DONE
    end

    def refused(obstacle)
      @listing.problems(obstacle.problems)
      @summary.say("changed no file: #{obstacle.shortfall}")
      ExitStatus::PROBLEM
    end

    def stopped(made, problems)
      detail(made)
      @listing.problems(problems)
      @summary.say("stopped with #{Tally.comments(made)} moved. Running the same command again finishes the move")
      ExitStatus::PROBLEM
    end

    def interrupted(made) = detail(made)

    private def detail(moves)
      @listing.moves(moves) unless @quiet
      # Quiet or not, nobody publishes a hidden note without being told.
      @listing.revealed(moves)
    end
  end
end
