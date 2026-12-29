# frozen_string_literal: true

module Conveyance
  class Destination < Data.define(:declaration, :claims)
    def self.among(moves)
      moves.group_by(&:declaration).map { |declaration, alike| new(declaration:, claims: alike.map(&:claim)) }
    end

    def problems = Claims.new(declaration:, claims:).problems

    def additions = declaration.text.empty? ? declaration.document(claims.fetch(0).comment) : []

    def removals = claims.map { |claim| claim.comment.removal }

    def copies = declaration.undocument
  end
end
