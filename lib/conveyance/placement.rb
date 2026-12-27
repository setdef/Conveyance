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
      homes = joined(comment.homes.map { |home| Path.new(file: home) }, " or ")
      places = joined(candidates.places, " and ")
      places.empty? ? ["has no declaration. Declare it in ", *homes] : ["is declared at ", *places, ". Keep one of them, or move it to ", *homes]
    end

    private def joined(parts, word) = parts.flat_map { |part| [word, part] }.drop(1)
  end
end
