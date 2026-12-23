# frozen_string_literal: true

module Conveyance
  class Proof
    def initialize(before, after, moves)
      @before = before
      @after = after
      @places = moves.to_h { |move| [move.comment.name, move.comment.place] }
    end

    def problems
      @after.merge(@before).reject { |name, _entry| same?(name) }.map do |name, entry|
        Problem.new(place: @places.fetch(name, entry.place), message: "#{name} would read differently in the documentation after the move. Write its comment in simpler markup, then run conveyance again.")
      end
    end

    private def same?(name) = @before[name]&.text == @after[name]&.text
  end
end
