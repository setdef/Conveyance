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

      report = session.report(root, quiet:)
      session.progress(quiet:).watch { |progress| carry_out(Work.new(root:, report:, progress:), session.language) }
    end

    private def carry_out(work, language) = check ? work.check(language, CommandText.new(folder:)) : work.move(language)
  end
end
