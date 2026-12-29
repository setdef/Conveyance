# frozen_string_literal: true

module Conveyance
  class Explanation
    def initialize(moved, uncovered, before)
      @moved = moved.flat_map(&:claims).uniq(&:name).to_h { |claim| [claim.name, claim] }
      @sharing = Sharing.new(@moved, before)
      @rivalries = Namesakes.among(@moved.values + uncovered.flat_map(&:claims)).slice(*@moved.keys)
    end

    def problems(differences)
      # A comment that says the same as the one that moves makes no difference.
      @rivalries.values.flat_map(&:problems) + differences.except(*@rivalries.keys).map { |name, entry| difference(name, entry) }
    end

    private def difference(name, entry)
      @sharing.problem(name) || Problem.new(place: @moved.fetch(name, entry).place, message: "#{name} would read differently in the documentation after the move. Move its comment by hand, and look at how it reads there.")
    end
  end
end
