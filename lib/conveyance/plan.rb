# frozen_string_literal: true

module Conveyance
  class Plan
    attr_reader :moves, :problems, :misreading

    def initialize(language, sources)
      reading = language.read(sources)
      @misreading = reading.misreading
      @places = reading.comments.map(&:place).uniq
      pairing = Pairing.new(reading)
      @moves = pairing.moves
      @rewrite = Rewrite.new(sources, pairing.destinations)
      objections = reading.problems + pairing.problems
      @problems = (objections.empty? ? differences(language) : objections).sort_by(&:place)
    end

    def changes = [problems, misreading].all?(&:empty?) ? @rewrite.changes : {}

    def shortfall = Shortfall.new(places: @places, problems:)

    private def differences(language) = moves.empty? ? [] : Outcome.new(language:, rewrite: @rewrite).problems(moves.map(&:comment))
  end
end
