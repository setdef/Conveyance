# frozen_string_literal: true

module Conveyance
  class Plan
    attr_reader :moves, :problems

    def initialize(language, sources)
      reading = language.read(sources)
      @places = reading.comments.map(&:place).uniq
      pairing = Pairing.new(reading)
      @moves = pairing.moves
      @rewrite = Rewrite.new(sources, pairing.destinations)
      @problems = Obstacles.new(language, sources, pairing, reading).before(@rewrite).sort_by(&:place)
    end

    def changes = problems.empty? ? @rewrite.changes : {}

    def shortfall = Shortfall.new(places: @places, problems:)
  end
end
