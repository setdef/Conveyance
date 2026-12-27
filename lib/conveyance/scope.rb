# frozen_string_literal: true

module Conveyance
  class Scope
    attr_reader :placements, :places

    def initialize(selection, placements)
      @selection = selection
      # A comment that documents two names moves whole.
      @places = placements.select { |placement| placement.within?(selection) }.to_set(&:place)
      @placements = Placements.new(placements.select { |placement| @places.include?(placement.place) })
    end

    def comments = placements.comments

    def cover_any?(comments) = @places.intersect?(comments.map(&:place))

    def objections(found)
      counted = found.select { |problem| concerns?(problem.place) }
      counted.empty? ? yield(comments) : counted
    end

    private def concerns?(place) = @places.include?(place) || @selection.include?(place.file)
  end
end
