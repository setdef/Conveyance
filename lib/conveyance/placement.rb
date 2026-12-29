# frozen_string_literal: true

module Conveyance
  class Placement < Data.define(:claim, :candidates)
    def landing
      declaration = candidates.nearest
      Landing.new(claim:, declaration:) if declaration
    end

    def within?(selection) = candidates.reach.any? { |place| selection.include?(place.file) }

    def problem
      return if claim.explained?

      objection = (found = landing) ? found.objection : Unsettled.new(candidates:).objection
      claim.problem(objection) if objection
    end
  end
end
