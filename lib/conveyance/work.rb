# frozen_string_literal: true

module Conveyance
  class Work
    def initialize(planning:, report:, progress:)
      @planning = planning
      @report = report
      @progress = progress
    end

    def list(command, status) = planned { |plan| @report.would_move(plan.moves, command, status) }

    def move
      planned do |plan|
        @progress.doing("writing the files")
        Transfer.new(project: @planning.project, plan:).report_to(@report)
      end
    end

    private def planned
      plan = @planning.plan(@progress)
      plan.problems.empty? ? yield(plan) : @report.refused(plan)
    end
  end
end
