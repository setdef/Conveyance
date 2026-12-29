# frozen_string_literal: true

module Conveyance
  class Decision < Data.define(:comment, :placements)
    def place = comment.place

    def within?(selection) = selection.include?(place.file) || placements.any? { |placement| placement.within?(selection) }

    def landings = placements.flat_map(&:landings)

    def settled? = placements.all?(&:settled?)

    def move = Move.new(comment:, landings:)

    def problems = placements.reject { |placement| placement.claim.explained? }.filter_map(&:problem)
  end
end
