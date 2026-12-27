# frozen_string_literal: true

module Conveyance
  class OpenReading
    def initialize(reading, left)
      @reading = reading
      @left = left
      @staying = Staying.new(reading, left)
    end

    def to_reading
      problems = @reading.problems.reject { |problem| @staying.include?(problem.place) }
      @reading.with(comments: kept(@reading.comments), declarations: @staying.declarations, problems:, explained: kept(@reading.explained))
    end

    # No comment is sent to a file that is left alone.
    private def kept(comments) = comments.reject { |comment| @staying.include?(comment.place) }.map { |comment| comment.homed_outside(@left) }
  end
end
