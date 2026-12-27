# frozen_string_literal: true

module Conveyance
  class Run < Data.define(:action, :move, :quiet)
    def answer(session)
      choice = Choice.new(session:, move:)
      report = session.report(choice.root, quiet:, selection: choice.selection)
      Work.new(planning: choice.planning, report:, progress: session.progress(quiet:)).carry_out(action)
    rescue Unready => error
      session.refuse(error.message)
    end
  end
end
