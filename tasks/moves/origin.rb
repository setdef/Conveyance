# frozen_string_literal: true

require_relative "alignment"
require_relative "answer"

module Moves
  # Where the comments of a project's declarations were before the check took them off,
  # +comments+, as what each says by its Place in the bare file. A move has to put them
  # back. In a real project, a few can't come back, as when a function is declared twice
  # or its comments differ, so +stopped+ and +away+ have how many runs stop at, and how
  # many don't come back. Those numbers change only when Conveyance does something else
  # than before, and a person looks at what that is before writing the new ones here.
  Origin = Data.define(:comments, :stopped, :away) do
    # What is wrong, by the kind of fault, given the Outcome of the move.
    def faults(project, outcome)
      after, messages = [outcome.after, outcome.messages]
      missing = comments.reject { |place, said| project.language.said(above(project, after, place)) == said }
      {
        "runs stopped at #{messages.size} comments, not #{stopped}" => (messages if messages.size != stopped),
        "#{missing.size} comments aren't back where they were, not #{away}" => (missing.map { |place, said| "#{place}: #{said.join(' ')}" } if missing.size != away),
      }.compact
    end

    private def above(project, after, place)
      before, now = [project.files, after].map { |files| files.fetch(place.path) }
      Alignment.new(before, now).added.fetch(project.language.top(before.lines, place.line), [])
    end
  end
end
