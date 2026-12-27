# frozen_string_literal: true

module Conveyance
  class Unsettled < Data.define(:candidates)
    def objection
      places = candidates.places
      return ["has no declaration. Declare it in ", *homes] if places.empty?

      found = ["is declared at ", *Series.new(items: places, word: "and").to_a, ". Keep one of them"] #: parts
      # Declarations in homes that leave no nearest one are in two or more of them,
      # so moving one into a home wouldn't help.
      found.push(", or move it to ", *homes) unless candidates.at_home? || candidates.homes.empty?
      found
    end

    private def homes = Series.new(items: candidates.homes.map { |home| Path.new(file: home) }, word: "or").to_a
  end
end
