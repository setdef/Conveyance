# frozen_string_literal: true

module Conveyance
  class Report
    ALL_MOVED = "every doc comment is on its declaration"

    private_constant :ALL_MOVED

    def initialize(listing:, quiet:)
      @listing = listing
      @quiet = quiet
    end

    def moved(moves)
      detail(moves)
      summarize(moves.empty? ? ALL_MOVED : "moved #{Tally.comments(moves)}")
      ExitStatus::DONE
    end

    def would_move(moves, command, status)
      # The list is why a check fails, so it prints when quiet too.
      return moved(moves) if moves.empty?

      @listing.moves(moves)
      @listing.revealed(moves)
      summarize("#{Tally.comments(moves)} would move. To move them, run #{command}")
      status
    end

    def refused(obstacle)
      @listing.problems(obstacle.problems)
      summarize("changed no file: #{obstacle.shortfall}")
      ExitStatus::PROBLEM
    end

    def stopped(made, problems)
      detail(made)
      @listing.problems(problems)
      summarize("stopped with #{Tally.comments(made)} moved. Running the same command again finishes the move")
      ExitStatus::PROBLEM
    end

    def interrupted(made) = detail(made)

    private def detail(moves)
      @listing.moves(moves) unless @quiet
      # Quiet or not, nobody publishes a hidden note without being told.
      @listing.revealed(moves)
    end

    private def summarize(text)
      @listing.console.say("conveyance: #{text}") unless @quiet
    end
  end
end
