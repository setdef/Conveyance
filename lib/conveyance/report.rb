# frozen_string_literal: true

module Conveyance
  class Report
    def initialize(listing, selection: WholeProject.new, omissions: [])
      @selection = selection
      @listing = listing
      @omissions = omissions
    end

    def about(plan) = Report.new(@listing, selection: @selection, omissions: plan.omissions(@selection))

    def moved(moves)
      interrupted(moves)
      sum_up(moves.empty? ? settled : "moved #{Tally.comments(moves)}")
      ExitStatus::DONE
    end

    def would_move(moves, status)
      return moved(moves) if moves.empty?

      # The list is why a check fails, so a quiet report has it too.
      @listing.moves(moves)
      @listing.revealed(moves)
      sum_up("#{Tally.comments(moves)} would move")
      status
    end

    def wrote(block)
      @listing.settings(block)
      ExitStatus::DONE
    end

    def refused(obstacle)
      @listing.problems(obstacle.problems)
      sum_up("changed no file: #{obstacle.shortfall}")
      ExitStatus::PROBLEM
    end

    def stopped(made, problems)
      interrupted(made)
      @listing.problems(problems)
      sum_up("stopped with #{Tally.comments(made)} moved. Running the same command again finishes the move")
      ExitStatus::PROBLEM
    end

    def interrupted(made)
      @listing.moves(made)
      @listing.revealed(made)
    end

    # One that would go into a header that is left out stays, and isn't on its declaration.
    private def settled = @omissions.empty? ? "every doc comment#{@selection} is on its declaration" : "no other doc comment#{@selection} has to move"

    private def sum_up(text)
      @listing.omissions(@omissions)
      # How the run ended comes last.
      @listing.note(text)
    end
  end
end
