# frozen_string_literal: true

module Conveyance
  class Staying
    attr_reader :declarations

    def initialize(reading, left)
      @left = left
      @declarations = reading.declarations.reject { |declaration| left.include?(declaration.place.file) }
      open = Declarations.new(@declarations)
      declared = Declarations.new(reading.declarations)
      # A comment stays for all its names when one of them makes it stay.
      @places = reading.comments.select { |comment| comment.claims.any? { |claim| !open.has?(claim.name) && claim.only_for?(declared, left) } }.to_set(&:place)
    end

    def include?(place) = @places.include?(place) || @left.include?(place.file)
  end
end
