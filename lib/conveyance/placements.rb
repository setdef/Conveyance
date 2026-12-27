# frozen_string_literal: true

module Conveyance
  class Placements < Data.define(:list)
    def comments = list.map(&:comment)

    def moves = list.reject(&:objection).filter_map(&:move)

    def problems = list.select(&:objection).map(&:problem)

    def without(comments) = with(list: list.reject { |placement| comments.include?(placement.comment) })
  end
end
