# frozen_string_literal: true

module Conveyance
  class WholePlan < Data.define(:plans, :unread)
    def moves = plans.flat_map(&:moves)

    def problems = [*unread, *placed]

    def changes = problems.empty? ? plans.flat_map(&:changes) : []

    def shortfall = Shortfall.new(places: plans.map(&:places).reduce(Set[], :|), problems: placed, unread:)

    # Sorted with their order, so that those at one place stay in it.
    private def placed = plans.flat_map(&:problems).sort_by.with_index { |problem, order| [problem.place, order] }
  end
end
