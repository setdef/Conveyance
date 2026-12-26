# frozen_string_literal: true

module Conveyance
  class Pairing
    attr_reader :scope

    def initialize(reading, selection)
      declarations = Declarations.new(reading.declarations)
      @placements = reading.comments.map { |comment| declarations.placement(comment) }
      @scope = Scope.new(selection, @placements)
    end

    def moves = movable(@scope.placements)

    def destinations = Destination.among(moves)

    def problems = @scope.placements.select(&:objection).map(&:problem) + contested.flat_map(&:problems)

    private def movable(placements) = placements.reject(&:objection).filter_map(&:move)

    private def contested
      # A comment outside the run can want the declaration of one that moves.
      Destination.among(movable(@placements)).select { |destination| @scope.cover_any?(destination.comments) }
    end
  end
end
