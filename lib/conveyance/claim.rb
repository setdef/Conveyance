# frozen_string_literal: true

module Conveyance
  class Claim < Data.define(:comment, :name)
    def place = comment.place

    def text = comment.text

    def explained? = comment.explained.include?(name)

    def placement(declared) = Placement.new(claim: self, candidates: Candidates.new(declarations: declared.named(name), homes: comment.homes))

    def problem(parts) = Problem.about(name, place, parts)
  end
end
