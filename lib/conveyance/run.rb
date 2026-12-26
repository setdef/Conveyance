# frozen_string_literal: true

module Conveyance
  class Run < Data.define(:action, :move, :quiet)
    # The exit status of each action that only lists, when a comment would move.
    LISTED = { "check" => ExitStatus::WOULD_MOVE, "dry-run" => ExitStatus::DONE }.freeze

    private_constant :LISTED

    def answer(session)
      folder = move.folder
      root = session.project_folder(folder)
      return session.misplaced(root, folder) unless root.root?

      report = session.report(root, quiet:)
      session.progress(quiet:).watch { |progress| carry_out(Work.new(root:, report:, progress:), session.kind.language(move.form)) }
    end

    private def carry_out(work, language)
      status = LISTED[action]
      status ? work.list(language, move, status) : work.move(language)
    end
  end
end
