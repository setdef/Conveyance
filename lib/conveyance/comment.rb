# frozen_string_literal: true

module Conveyance
  class Comment < Data.define(:place, :names, :explained, :notice, :text, :lines, :homes, :removal, :revealed)
    def claims = names.map { |name| Claim.new(comment: self, name:) }

    def decision(declared) = Decision.new(comment: self, placements: claims.map { |claim| claim.placement(declared) })

    def homed_outside(left) = with(homes: homes.reject { |home| left.include?(home) })

    def before(edits) = with(place: edits.place_before(place))

    def problem(parts) = Problem.about(names.fetch(0), place, parts)
  end
end
