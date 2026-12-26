# frozen_string_literal: true

module Conveyance
  class Init < Data.define(:command, :quiet)
    def answer(session)
      root = session.project_folder(command.folder)
      session.report(root, quiet:).wrote(NewSettings.new(session:, command:).write_in(root))
    rescue Unready => error
      session.refuse(error.message)
    end
  end
end
