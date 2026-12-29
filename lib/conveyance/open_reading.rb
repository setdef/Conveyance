# frozen_string_literal: true

module Conveyance
  class OpenReading
    def initialize(reading, left)
      @reading = reading
      @left = left
      @declared = Declarations.new(reading.declarations)
      @open = Declarations.new(declarations)
    end

    def to_reading
      kept, comments = @reading.comments.partition { |comment| keep?(comment) }
      places = kept.to_set(&:place)
      problems = @reading.problems.reject { |problem| places.include?(problem.place) || left_alone?(problem) }
      @reading.with(comments: comments.map { |comment| comment.homed_outside(@left) }, declarations:, problems:)
    end

    private def declarations = @reading.declarations.reject { |declaration| left_alone?(declaration) }

    private def keep?(comment)
      # A comment stays for all its names when one of them makes it stay.
      left_alone?(comment) || comment.claims.any? { |claim| only_left?(claim) }
    end

    private def only_left?(claim)
      name = claim.name
      !@open.has?(name) && (@declared.has?(name) || claim.comment.homes.all? { |home| @left.include?(home) })
    end

    private def left_alone?(thing) = @left.include?(thing.place.file)
  end
end
