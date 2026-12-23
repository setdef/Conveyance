# frozen_string_literal: true

module Conveyance
  class Run < Data.define(:folder, :check, :quiet)
    def self.from(flags)
      folder = flags.fetch("project", ".")
      return Mistake.new(message: "-C was given an empty folder name") if folder.empty?

      new(folder:, check: flags.key?("check"), quiet: flags.key?("quiet"))
    end

    def answer(session)
      root = session.project_folder(folder)
      return session.misplaced(root, folder) unless root.root?

      work_in(root, session.language, session.report(root, quiet:))
    end

    private def work_in(root, language, report)
      sources = root.read
      planned(root.project, sources, Plan.new(language, sources), report)
    rescue FileError => error
      report.refused(error.problems)
    end

    private def planned(project, sources, plan, report)
      problems = plan.problems
      return report.refused(problems, plan.shortfall) if problems.any?
      return report.would_move(plan.moves, CommandText.new(folder:)) if check

      Transfer.new(project:, sources:, plan:).report_to(report)
    end
  end
end
