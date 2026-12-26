# frozen_string_literal: true

module Conveyance
  class Work
    def initialize(project:, layout:, report:, progress:)
      @project = project
      @layout = layout
      @report = report
      @progress = progress
    end

    def list(language, command, status) = planned(language) { |plan| @report.would_move(plan.moves, command, status) }

    def move(language)
      planned(language) do |plan, sources|
        @progress.doing("writing the files")
        Transfer.new(project: @project, sources:, plan:).report_to(@report)
      end
    end

    private def planned(language)
      sources = @layout.read(@project)
      @progress.doing("working out the moves")
      plan = Plan.new(language, sources)
      plan.problems.empty? ? yield(plan, sources) : @report.refused(plan)
    rescue FileError => error
      @report.refused(error)
    end
  end
end
