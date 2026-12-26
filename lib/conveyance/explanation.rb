# frozen_string_literal: true

module Conveyance
  class Explanation
    def initialize(moved, uncovered)
      @moved = moved.uniq(&:name).to_h { |comment| [comment.name, comment] }
      @rivalries = Namesakes.among(@moved.values + uncovered).transform_values(&:problems)
    end

    def problems(differences) = differences.flat_map { |name, entry| @rivalries.fetch(name) { [difference(name, entry)] } }

    private def difference(name, entry)
      Problem.new(place: @moved.fetch(name, entry).place, message: "#{name} would read differently in the documentation after the move. Move its comment by hand, and look at how it reads there.")
    end
  end
end
