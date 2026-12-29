# frozen_string_literal: true

module Conveyance
  class Placement < Data.define(:claim, :candidates)
    def landing
      nearest = nearest_landing
      nearest unless nearest&.objection
    end

    def within?(selection) = candidates.reach.any? { |place| selection.include?(place.file) }

    def problem
      return if claim.explained?

      objection = (one = nearest_landing) ? one.objection : Unsettled.new(candidates:).objection
      claim.problem(objection) if objection
    end

    private def nearest_landing
      declaration = candidates.nearest
      Landing.new(claim:, declaration:) if declaration
    end
  end
end
