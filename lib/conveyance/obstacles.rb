# frozen_string_literal: true

module Conveyance
  class Obstacles
    def initialize(language, sources, pairing, reading)
      @language = language
      @sources = sources
      @pairing = pairing
      @reading = reading
    end

    def before(rewrite)
      problems = untakeable + @pairing.problems
      problems.empty? ? differences(rewrite) : problems
    end

    # The language is asked what taking the comments out would break only when it
    # can take each of them.
    private def untakeable
      found = @reading.problems
      found.empty? ? @language.objections(@sources, @reading.comments) : found
    end

    private def differences(rewrite)
      moves = @pairing.moves
      moves.empty? ? [] : Outcome.new(language: @language, rewrite:).problems(moves.map(&:comment))
    end
  end
end
