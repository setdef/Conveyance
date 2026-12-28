# frozen_string_literal: true

module Conveyance
  class Shortfall < Data.define(:places, :problems, :unread)
    def to_s
      stuck = places & problems.map(&:place)
      # Nobody knows how many comments are in what couldn't be read.
      return StuckComments.new(stuck:, places:).to_s if stuck.any? && unread.empty?

      "#{Tally.of('problem', problems + unread)}, and this version moves doc comments only once every problem is solved"
    end
  end
end
