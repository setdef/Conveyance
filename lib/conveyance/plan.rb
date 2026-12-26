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
      objections = untakeable(language, sources, reading) + pairing.problems
      @problems = (objections.empty? ? differences(language) : objections).sort_by(&:place)
    end

    def changes = problems.empty? ? @rewrite.changes : {}

    def shortfall = Shortfall.new(places: @places, problems:)

    # The language is asked what taking the comments out would break only when it
    # can take each of them.
    private def untakeable(language, sources, reading)
      found = reading.problems
      found.empty? ? language.objections(sources, reading.comments) : found
    end

    private def differences(language) = moves.empty? ? [] : Outcome.new(language:, rewrite: @rewrite).problems(moves.map(&:comment))
  end
end
