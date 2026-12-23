# frozen_string_literal: true

module Conveyance
  class Rewrite < Data.define(:sources, :destinations)
    def changes = documented.changes_since(sources).merge(finished.changes_since(documented))

    def finished = documented.revise(destinations.flat_map(&:moves).map { |move| move.comment.removal })

    # A stopped run leaves a comment both in the implementation and on its
    # declaration, where a documentation tool prints it twice. The documentation
    # to match is the one without the copy.
    def original = sources.revise(destinations.flat_map { |destination| destination.declaration.undocument })

    private def documented = sources.revise(destinations.flat_map(&:additions))
  end
end
