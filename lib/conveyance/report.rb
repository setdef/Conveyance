# frozen_string_literal: true

module Conveyance
  class Report
    def initialize(listing:, selection:, quiet:, omissions: [])
      @selection = selection
      @summary = Summary.new(console: listing.console, quiet:)
      @listing = listing
      @quiet = quiet
      @omissions = omissions
    end

    def about(plan) = @quiet ? self : Report.new(listing: @listing, selection: @selection, quiet: false, omissions: plan.omissions(@selection))

    def moved(moves)
      detail(moves)
      sum_up(moves.empty? ? settled : "moved #{Tally.comments(moves)}")
      ExitStatus::DONE
    end

    def would_move(moves, status)
      # The list is why a check fails, so it prints when quiet too.
      return moved(moves) if moves.empty?

      @listing.moves(moves)
      @listing.revealed(moves)
      sum_up("#{Tally.comments(moves)} would move")
      status
    end

    def wrote(block)
      @summary.say("wrote #{Path.new(file: Settings::FILE).from(@listing.from)}:", *block.to_s.lines(chomp: true))
      ExitStatus::DONE
    end

    def refused(obstacle)
      @listing.problems(obstacle.problems)
      sum_up("changed no file: #{obstacle.shortfall}")
      ExitStatus::PROBLEM
    end

    def stopped(made, problems)
      detail(made)
      @listing.problems(problems)
      sum_up("stopped with #{Tally.comments(made)} moved. Running the same command again finishes the move")
      ExitStatus::PROBLEM
    end

    def interrupted(made) = detail(made)

    # One that would go into a header that is left out stays, and isn't on its declaration.
    private def settled = @omissions.empty? ? "every doc comment#{@selection} is on its declaration" : "no other doc comment#{@selection} has to move"

    private def sum_up(text)
      @omissions.each { |omission| @summary.say(omission.line_from(@listing.from)) }
      # How the run ended comes last.
      @summary.say(text)
    end

    private def detail(moves)
      @listing.moves(moves) unless @quiet
      # Quiet or not, nobody publishes a hidden note without being told.
      @listing.revealed(moves)
    end
  end
end
