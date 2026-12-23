# frozen_string_literal: true

module Conveyance
  class Pairing
    attr_reader :moves

    def initialize(reading)
      declarations = Declarations.new(reading.declarations)
      @refused, granted = reading.comments.flat_map { |comment| declarations.claims(comment) }.partition(&:objection)
      @moves = granted.map(&:move)
    end

    def problems = @refused.map(&:problem) + rivalries

    private def rivalries
      firsts = moves.group_by(&:declaration).transform_values(&:first)
      moves.filter_map { |move| move.rivalry(firsts.fetch(move.declaration)) }
    end
  end
end
