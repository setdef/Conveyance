# frozen_string_literal: true

module Conveyance
  class Pairing
    attr_reader :scope

    def initialize(reading, selection)
      declarations = Declarations.new(reading.declarations)
      @placements = Placements.new(reading.comments.flat_map(&:claims).map { |claim| claim.placement(declarations) })
      @scope = Scope.new(selection, @placements.list)
    end

    def moves = @scope.placements.moves

    def destinations = Destination.among(moves)

    def problems = @scope.placements.unexplained.problems + contested.flat_map(&:problems)

    private def contested
      # A comment outside the run can want the declaration of one that moves.
      Destination.among(@placements.moves).select { |destination| @scope.cover_any?(destination.claims.map(&:comment)) }
    end
  end
end
