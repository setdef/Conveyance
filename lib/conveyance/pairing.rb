# frozen_string_literal: true

module Conveyance
  class Pairing
    attr_reader :moves, :problems

    def initialize(reading)
      declared = Hash.new { |_declared, _name| [] }
      reading.declarations.each { |declaration| declaration.names.each { |name| declared[name] += [declaration] } }
      claims = reading.comments.flat_map { |comment| comment.names.map { |name| Claim.new(comment:, name:, declarations: declared[name]) } }
      refused, granted = claims.partition(&:objection)
      @moves = granted.map(&:move)
      @problems = refused.map(&:problem) + rivalries
    end

    private def rivalries
      @moves.group_by(&:declaration).values.flat_map do |moves|
        moves.filter_map { |move| move.rivalry(moves.fetch(0)) }
      end
    end
  end
end
