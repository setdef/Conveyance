# frozen_string_literal: true

module Conveyance
  class Shortfall < Data.define(:places, :problems)
    def to_s
      unplaced = places & problems.map(&:place)
      return Tally.of("problem", problems).to_s if unplaced.empty?

      "#{unplaced.size} of #{Tally.of('doc comment', places)} can't be placed"
    end
  end
end
