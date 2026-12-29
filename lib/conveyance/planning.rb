# frozen_string_literal: true

module Conveyance
  class Planning < Data.define(:languages, :project, :selection)
    def plan(progress)
      progress.doing("reading the project")
      found = Attempts.new(languages) { |language| LanguageFiles.in(project, language) }
      progress.doing("working out the moves")
      made = Attempts.new(found.results) { |files| files.plan(selection) }
      WholePlan.new(plans: made.results, unread: found.problems | made.problems, left_out: found.results.flat_map(&:left_out))
    end
  end
end
