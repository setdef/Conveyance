# frozen_string_literal: true

module Conveyance
  class Shortfall < Data.define(:places, :problems)
    def to_s
      unplaced = places & problems.map(&:place)
      return Tally.new(number: problems.size, noun: "problem").to_s if unplaced.empty?

      "#{unplaced.size} of #{Tally.new(number: places.size, noun: 'doc comment')} can't be placed"
    end
  end
end
