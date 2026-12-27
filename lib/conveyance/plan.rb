# frozen_string_literal: true

module Conveyance
  class Plan
    attr_reader :moves, :problems, :places

    def initialize(language, sources, selection: WholeProject.new, left: LeftAlone.new)
      reading = OpenReading.new(language.read(sources), left).to_reading
      pairing = Pairing.new(reading, selection)
      @places = pairing.scope.places
      @moves = pairing.moves
      @rewrite = Rewrite.new(sources, pairing.destinations)
      @problems = Obstacles.new(language, sources, pairing, reading.problems).before(@rewrite).sort_by(&:place)
    end

    def changes = problems.empty? ? @rewrite.changes : []
  end
end
