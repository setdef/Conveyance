# frozen_string_literal: true

module Conveyance
  class Proof
    def initialize(before, after)
      @before = before
      @after = after
    end

    def problems
      @after.merge(@before).reject { |name, _entry| same?(name) }.map do |name, entry|
        Problem.new(place: entry.place, message: "#{name}: its documentation would read differently after the move")
      end
    end

    private def same?(name) = @before[name]&.text == @after[name]&.text
  end
end
