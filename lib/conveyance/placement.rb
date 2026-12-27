# frozen_string_literal: true

module Conveyance
  class Placement < Data.define(:comment, :candidates)
    def move
      declaration = candidates.nearest
      Move.new(comment:, declaration:) if declaration
    end

    def place = comment.place

    def within?(selection) = [place, *candidates.reach].any? { |spot| selection.include?(spot.file) }

    def problem = comment.problem(objection.to_a)

    def objection
      move = self.move
      move ? move.objection : Homeless.new(comment:, candidates:).objection
    end
  end
end
