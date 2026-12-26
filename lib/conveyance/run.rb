# frozen_string_literal: true

module Conveyance
  class Run < Data.define(:action, :move, :quiet)
    # The exit status of each action that only lists, when a comment would move.
    LISTED = { "check" => ExitStatus::WOULD_MOVE, "dry-run" => ExitStatus::DONE }.freeze

    private_constant :LISTED

    def answer(session)
      choice = Choice.new(session:, move:)
      language = choice.language
      root = choice.root
      layout = choice.kind.layout
      report = session.report(root, quiet:)
      session.progress(quiet:).watch { |progress| carry_out(Work.new(project: root.project, layout:, report:, progress:), language) }
    rescue Unready => error
      session.refuse(error.message)
    end

    private def carry_out(work, language)
      status = LISTED[action]
      status ? work.list(language, move, status) : work.move(language)
    end
  end
end
