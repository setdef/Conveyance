# frozen_string_literal: true

module Conveyance
  class Comment < Data.define(:place, :name, :notice, :text, :lines, :home, :removal)
    def problem(parts) = Problem.new(place:, message: ["#{name} ", *parts, ", then run conveyance again."])
  end
end
