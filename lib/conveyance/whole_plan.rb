# frozen_string_literal: true

module Conveyance
  class WholePlan < Data.define(:plans, :unread, :left_out)
    def omissions(selection) = left_out.map { |one| one.omission(selection) }.reject(&:none?)

    def moves = plans.flat_map(&:moves)

    def problems = [*unread, *placed]

    def changes = problems.empty? ? plans.flat_map(&:changes) : []

    def shortfall = Shortfall.new(places: plans.map(&:places).reduce(Set[], :|), problems: placed, unread:)

    private def placed = Place.in_order(plans.flat_map(&:problems))
  end
end
