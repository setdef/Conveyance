# frozen_string_literal: true

module Conveyance
  class Unsettled < Data.define(:candidates)
    def objection
      places = candidates.places
      return ["has no declaration. Declare it in ", *homes] if places.empty?

      ["is declared at ", *Series.new(items: places, word: "and").to_a, ". Keep one of them", *elsewhere]
    end

    private def elsewhere
      # With declarations in two homes, moving one into a home wouldn't help.
      (candidates.several_at_home? || candidates.homes.empty?) ? [] : [", or move it to ", *homes] #: parts
    end

    private def homes = Series.new(items: candidates.homes.map { |home| Path.new(file: home) }, word: "or").to_a
  end
end
