# frozen_string_literal: true

module Conveyance
  class Claims < Data.define(:declaration, :claims)
    def problems = Namesakes.among(claims).values.flat_map(&:problems) + clashes.map { |claim| claim.problem(clash) }

    # Those on other names than the first, since the namesakes have the rest.
    private def clashes = claims.uniq(&:name).reject { |claim| claim.text == first.text }

    private def clash = ["gets a different comment at ", first.place, " for the same declaration, ", declaration.place, ". Make the two the same"]

    private def first = claims.fetch(0)
  end
end
