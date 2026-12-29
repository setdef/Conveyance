# frozen_string_literal: true

module Conveyance
  class Rewrite
    attr_reader :original, :finished

    def initialize(sources, moves)
      destinations = Destination.among(moves.flat_map(&:landings))
      additions = destinations.flat_map(&:additions)
      @sources = sources
      @signatures = additions.map { |edit| edit.place.file }
      # A stopped run leaves a comment both in the implementation and on its
      # declaration, where a documentation tool prints it twice. The
      # documentation to match is the one without the copy.
      @original = sources.revise(Edits.new(destinations.flat_map(&:copies)))
      @edits = Edits.new(additions + moves.map { |move| move.comment.removal })
      @finished = sources.revise(@edits)
    end

    def restore(comments) = comments.map { |comment| comment.before(@edits) }

    def changes = finished.changes_since(@sources).partition { |revision| @signatures.include?(revision.file) }.flatten
  end
end
