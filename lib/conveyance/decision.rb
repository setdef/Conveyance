# frozen_string_literal: true

module Conveyance
  class Decision < Data.define(:comment, :placements)
    def place = comment.place

    def within?(selection) = selection.include?(place.file) || placements.any? { |placement| placement.within?(selection) }

    def landings = placements.filter_map(&:landing)

    def move
      found = landings
      Move.new(comment:, landings: found) if found.size == placements.size
    end

    def problems = placements.filter_map(&:problem)
  end
end
