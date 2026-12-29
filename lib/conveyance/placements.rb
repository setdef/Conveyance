# frozen_string_literal: true

module Conveyance
  class Placements < Data.define(:list)
    def comments = list.map { |placement| placement.claim.comment }.uniq

    def moves = list.reject(&:objection).filter_map(&:move)

    def problems = list.select(&:objection).map(&:problem)

    def unexplained = with(list: list.reject { |placement| placement.claim.explained? })
  end
end
