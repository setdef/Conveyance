# frozen_string_literal: true

module Conveyance
  class Homeless < Data.define(:comment, :candidates)
    def objection
      homes = joined(comment.homes.map { |home| Path.new(file: home) }, " or ")
      places = joined(candidates.places, " and ")
      places.empty? ? ["has no declaration. Declare it in ", *homes] : ["is declared at ", *places, ". Keep one of them, or move it to ", *homes]
    end

    private def joined(parts, word) = parts.flat_map { |part| [word, part] }.drop(1)
  end
end
