# frozen_string_literal: true

module Conveyance
  class Claim < Data.define(:comment, :name, :declarations)
    def move = Move.new(comment:, name:, declaration: nearest.fetch(0))

    def problem = Problem.new(place: comment.place, message: "#{name}: #{objection}")

    def objection
      return "no signature file declares it" if declarations.empty?
      return "#{places.join(' and ')} declare it, and none of them is in #{comment.home}" if places.map(&:file).uniq.size > 1

      move.objection
    end

    private def places = nearest.map(&:place)

    private def nearest
      at_home = declarations.select { |declaration| declaration.place.file == comment.home }
      at_home.empty? ? declarations : at_home
    end
  end
end
