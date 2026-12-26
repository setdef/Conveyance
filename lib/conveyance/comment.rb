# frozen_string_literal: true

module Conveyance
  class Comment < Data.define(:place, :name, :notice, :text, :lines, :home, :removal, :revealed)
    def problem(parts) = Problem.new(place:, message: ["#{name} ", *parts, "."])
  end
end
