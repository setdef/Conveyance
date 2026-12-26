# frozen_string_literal: true

module Conveyance
  class Destination < Data.define(:declaration, :comments)
    def self.among(moves)
      moves.group_by(&:declaration).map { |declaration, alike| new(declaration:, comments: alike.map(&:comment)) }
    end

    def problems = Claims.new(declaration:, comments:).problems

    def additions = declaration.text.empty? ? declaration.document(comments.fetch(0)) : []

    def removals = comments.map(&:removal)

    def copies = declaration.undocument
  end
end
