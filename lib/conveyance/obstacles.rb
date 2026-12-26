# frozen_string_literal: true

module Conveyance
  class Obstacles
    def initialize(language, sources, pairing, found)
      @language = language
      @sources = sources
      @pairing = pairing
      @found = found
    end

    def before(rewrite)
      problems = untakeable + @pairing.problems
      problems.empty? ? differences(rewrite) : problems
    end

    private def untakeable = @pairing.scope.objections(@found) { |comments| @language.objections(@sources, comments) }

    private def differences(rewrite)
      moves = @pairing.moves
      moves.empty? ? [] : Outcome.new(language: @language, rewrite:).problems(moves.map(&:comment))
    end
  end
end
