# frozen_string_literal: true

module Conveyance
  class Staying
    attr_reader :declarations

    def initialize(reading, left)
      @left = left
      @declarations = reading.declarations.reject { |declaration| left.include?(declaration.place.file) }
      open = Declarations.new(@declarations)
      declared = Declarations.new(reading.declarations)
      # A comment that documents two names stays whole when either makes it stay.
      @places = reading.comments.reject { |comment| open.has?(comment.name) }.select { |comment| comment.only_for?(declared, left) }.to_set(&:place)
    end

    def include?(place) = @places.include?(place) || @left.include?(place.file)
  end
end
