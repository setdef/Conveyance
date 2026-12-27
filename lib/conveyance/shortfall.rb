# frozen_string_literal: true

module Conveyance
  class Shortfall < Data.define(:places, :problems, :unread)
    def to_s
      unplaced = places & problems.map(&:place)
      # Nobody knows how many comments are in what couldn't be read.
      return Tally.of("problem", problems + unread).to_s if unplaced.empty? || unread.any?

      "#{unplaced.size} of #{Tally.of('doc comment', places)} can't be placed"
    end
  end
end
