# frozen_string_literal: true

module Conveyance
  class Comment < Data.define(:place, :names, :text, :home, :removal)
    def problem(message) = Problem.new(place:, message:)
  end
end
