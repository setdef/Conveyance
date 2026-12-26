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
      move ? move.objection : homeless
    end

    private def homeless
      home = Path.new(file: comment.home)
      places = candidates.places.flat_map { |place| [" and ", place] }.drop(1)
      places.empty? ? ["has no declaration. Declare it in ", home] : ["is declared at ", *places, ". Keep one of them, or move it to ", home]
    end
  end
end
