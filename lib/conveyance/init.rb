# frozen_string_literal: true

module Conveyance
  class Init < Data.define(:command, :quiet, :asks)
    def answer(session)
      root = session.project_folder(command.folder)
      block = NewSettings.new(session:, command:, prompt: prompt(session)).write_in(root)
      session.listing(root).settings(block) unless quiet
      ExitStatus::DONE
    rescue Unready => error
      session.refuse(error.message)
    end

    private def prompt(session) = asks ? session.prompt : NoPrompt.new
  end
end
