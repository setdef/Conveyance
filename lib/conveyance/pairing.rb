# frozen_string_literal: true

module Conveyance
  class Pairing
    attr_reader :scope

    def initialize(reading, selection)
      declarations = Declarations.new(reading.declarations)
      @explained = reading.explained
      @placements = Placements.new(reading.comments.map { |comment| declarations.placement(comment) })
      @scope = Scope.new(selection, @placements.list)
    end

    def moves = @scope.placements.moves

    def destinations = Destination.among(moves)

    def problems = @scope.placements.without(@explained).problems + contested.flat_map(&:problems)

    private def contested
      # A comment outside the run can want the declaration of one that moves.
      Destination.among(@placements.moves).select { |destination| @scope.cover_any?(destination.comments) }
    end
  end
end
