# frozen_string_literal: true

module Conveyance
  class QuietReport < Report
    def about(_plan) = self

    def wrote(_block) = ExitStatus::DONE

    def interrupted(made)
      # Quiet or not, nobody publishes a hidden note without being told.
      @listing.revealed(made)
    end

    private def sum_up(_text)
      # The exit status says how the run ended.
    end
  end
end
