# frozen_string_literal: true

module Conveyance
  class Plan
    attr_reader :moves, :problems, :places

    def initialize(language, sources, selection:, left:)
      reading = OpenReading.new(language.read(sources), left).to_reading
      pairing = Pairing.new(reading, selection)
      @places = pairing.scope.places
      @moves = pairing.moves
      @rewrite = Rewrite.new(sources, Moves.new(@moves))
      @problems = Obstacles.new(language, sources, pairing, reading.problems).before(@rewrite)
    end

    def changes = @rewrite.changes
  end
end
