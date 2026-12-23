# frozen_string_literal: true

module Conveyance
  class Plan
    attr_reader :moves, :problems

    def initialize(language, sources)
      reading = language.read(sources)
      pairing = Pairing.new(reading)
      @moves = pairing.moves
      @rewrite = Rewrite.new(sources:, destinations: pairing.destinations)
      objections = reading.problems + pairing.problems
      @problems = (objections.empty? ? differences(language) : objections).sort_by(&:place)
    end

    def changes = problems.empty? ? @rewrite.changes : {}

    private def differences(language)
      return [] if moves.empty?

      Proof.new(language.render(@rewrite.original), language.render(@rewrite.finished)).problems
    end
  end
end
