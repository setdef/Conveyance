# frozen_string_literal: true

module Conveyance
  class Unsettled < Data.define(:claim, :candidates)
    def landings = []

    def settled? = false

    def within?(selection) = places.any? { |place| selection.include?(place.file) }

    def problem = claim.problem(objection)

    private def objection
      return ["has no declaration. Declare it in ", *homes] if places.empty?

      found = ["is declared at ", *Series.new(items: places, word: "and").to_a, ". Keep one of them"] #: parts
      # Declarations in homes that leave no nearest one are in two or more of them,
      # so moving one into a home wouldn't help.
      found.push(", or move it to ", *homes) unless candidates.at_home? || candidates.homes.empty?
      found
    end

    private def places = candidates.places

    private def homes = Series.of_files(candidates.homes).to_a
  end
end
