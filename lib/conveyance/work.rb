# frozen_string_literal: true

module Conveyance
  class Work
    # The exit status of each action that only lists, when a comment would move.
    LISTED = { "check" => ExitStatus::WOULD_MOVE, "dry-run" => ExitStatus::DONE }.freeze

    private_constant :LISTED

    def initialize(planning:, report:, progress:)
      @planning = planning
      @report = report
      @progress = progress
    end

    def carry_out(action)
      plan = @planning.plan(@progress)
      report = @report.about(plan)
      return report.refused(plan) if plan.problems.any?

      status = LISTED[action]
      status ? report.would_move(plan.moves, status) : write(plan, report)
    end

    private def write(plan, report)
      @progress.doing("writing the files")
      Transfer.new(project: @planning.project, plan:).report_to(report)
    end
  end
end
