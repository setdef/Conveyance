# frozen_string_literal: true

module Conveyance
  class Rewrite
    attr_reader :original, :finished

    def initialize(sources, destinations)
      additions = destinations.flat_map(&:additions)
      @sources = sources
      @signatures = additions.map { |edit| edit.place.file }
      # A stopped run leaves a comment both in the implementation and on its
      # declaration, where a documentation tool prints it twice. The
      # documentation to match is the one without the copy.
      @original = sources.revise(destinations.flat_map(&:copies))
      @finished = sources.revise(additions + destinations.flat_map(&:removals))
    end

    def changes
      changed = finished.changes_since(@sources)
      changed.slice(*@signatures).merge(changed)
    end
  end
end
