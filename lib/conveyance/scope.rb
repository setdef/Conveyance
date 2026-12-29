# frozen_string_literal: true

module Conveyance
  class Scope
    attr_reader :decisions, :places

    def initialize(selection, decisions)
      @selection = selection
      @places = decisions.select { |decision| decision.within?(selection) }.to_set(&:place)
      # An edit takes whole lines, so two comments that start on one line are in a run together.
      @decisions = decisions.select { |decision| @places.include?(decision.place) }
    end

    def comments = decisions.map(&:comment)

    def cover_any?(claims) = claims.any? { |claim| @places.include?(claim.place) }

    def objections(found)
      counted = found.select { |problem| concerns?(problem.place) }
      counted.empty? ? yield(comments) : counted
    end

    private def concerns?(place) = @places.include?(place) || @selection.include?(place.file)
  end
end
