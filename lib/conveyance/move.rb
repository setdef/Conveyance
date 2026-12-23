# frozen_string_literal: true

module Conveyance
  class Move < Data.define(:comment, :name, :declaration)
    def to_s = "#{comment.place}: #{name} -> #{declaration.place}"

    def problem(message) = Problem.new(place: comment.place, message: "#{name}: #{message}")
  end
end
