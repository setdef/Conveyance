# frozen_string_literal: true

module Conveyance
  class Comment < Data.define(:place, :name, :notice, :text, :lines, :homes, :removal, :revealed)
    def placement(declared) = Placement.new(comment: self, candidates: Candidates.new(declarations: declared.named(name), homes:))

    def only_for?(declared, left) = declared.has?(name) || homes.all? { |home| left.include?(home) }

    def homed_outside(left) = with(homes: homes.reject { |home| left.include?(home) })

    def before(edits) = with(place: edits.place_before(place))

    def problem(parts) = Problem.new(place:, message: ["#{name} ", *parts, "."])
  end
end
