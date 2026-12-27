# frozen_string_literal: true

module Conveyance
  class Unready < Error
    def problems = [PlacelessProblem.new(message:)]
  end
end
