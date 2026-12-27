# frozen_string_literal: true

module Conveyance
  class PlacelessProblem < Data.define(:message)
    def line_from(_folder) = "conveyance: #{message}"
  end
end
