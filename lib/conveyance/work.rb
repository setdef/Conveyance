# frozen_string_literal: true

module Conveyance
  class Work
    def initialize(language:, project:, selection:, report:, progress:)
      @language = language
      @project = project
      @selection = selection
      @report = report
      @progress = progress
    end

    def list(command, status) = planned { |plan| @report.would_move(plan.moves, command, status) }

    def move
      planned do |plan, sources|
        @progress.doing("writing the files")
        Transfer.new(project: @project, sources:, plan:).report_to(@report)
      end
    end

    private def planned
      sources = @language.layout.read(@project)
      @progress.doing("working out the moves")
      plan = Plan.new(@language, sources, selection: @selection)
      plan.problems.empty? ? yield(plan, sources) : @report.refused(plan)
    rescue FileError => error
      @report.refused(error)
    end
  end
end
