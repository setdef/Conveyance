# frozen_string_literal: true

module Conveyance
  class Transfer
    def initialize(project:, sources:, plan:)
      @project = project
      @sources = sources
      @moves = plan.moves
      @changes = plan.changes
      @written = []
    end

    def report_to(report)
      @project.write(@changes, @sources) { |file| @written << file }
      report.moved(@moves)
    rescue FileError => error
      @written.empty? ? report.refused(error.problems) : report.stopped(made, error.problems)
    rescue SignalException => signal
      report.interrupted(made)
      raise Unfinished, signal.signo
    end

    private def made
      unwritten = @changes.keys - @written
      @moves.reject { |move| move.files.intersect?(unwritten) }
    end
  end
end
