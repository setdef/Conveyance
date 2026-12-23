# frozen_string_literal: true

module Conveyance
  class Pairing
    attr_reader :moves

    def initialize(reading)
      declarations = Declarations.new(reading.declarations)
      @refused, accepted = reading.comments.flat_map { |comment| declarations.placements(comment) }.partition(&:objection)
      @moves = accepted.map(&:move)
    end

    def destinations = moves.group_by(&:declaration).map { |declaration, moves| Destination.new(declaration:, moves:) }

    def problems = @refused.map(&:problem) + destinations.flat_map(&:problems)
  end
end
