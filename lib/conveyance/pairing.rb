# frozen_string_literal: true

module Conveyance
  class Pairing
    attr_reader :scope

    def initialize(reading, selection)
      declarations = Declarations.new(reading.declarations)
      @decisions = reading.comments.map { |comment| comment.decision(declarations) }
      @scope = Scope.new(selection, @decisions)
    end

    def moves = @scope.decisions.select { |decision| decision.landings.reject(&:objection).size == decision.placements.size }.map(&:move)

    def problems = @scope.decisions.flat_map(&:problems) + contested.flat_map(&:problems)

    private def contested
      # A comment outside the run can want the declaration of one that moves.
      Destination.among(@decisions.flat_map(&:landings).reject(&:objection)).select { |destination| @scope.cover_any?(destination.claims) }
    end
  end
end
