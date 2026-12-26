# frozen_string_literal: true

module Conveyance
  class NewSettings < Data.define(:session, :command)
    def write_in(root) = session.explaining(root) { write(NewFile.new(root: root.path, file: Settings::FILE), root) }

    private def write(file, root)
      file.expect_none
      root.confirm(command.folder, session.layouts(command.kinds))
      settings = Answers.new(session:, command:).settings
      file.create("#{settings}\n")
      settings
    end
  end
end
