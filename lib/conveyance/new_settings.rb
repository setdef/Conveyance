# frozen_string_literal: true

module Conveyance
  class NewSettings < Data.define(:session, :command, :prompt)
    def write_in(root) = session.explaining(root) { write(NewFile.new(root: root.path, file: Settings::FILE), root) }

    private def write(file, root)
      file.expect_none
      root.confirm(session.kinds.layouts(command.kinds))
      Answers.new(session:, command:, prompt:).settings(root).tap { file.create("#{it}\n") }
    end
  end
end
