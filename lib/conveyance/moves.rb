# frozen_string_literal: true

module Conveyance
  class Moves
    include Enumerable

    def initialize(moves)
      @moves = moves
    end

    def each(&) = @moves.each(&)

    def comments = map(&:comment)

    def destinations = Destination.among(flat_map(&:landings))
  end
end
