# frozen_string_literal: true

module Conveyance
  class Choice < Data.define(:session, :move)
    def root = session.project_folder(move.folder)

    def language
      kind = session.kind
      kind.language(settings.form(kind.label, move))
    rescue FileError => error
      raise Unready, error.first_from(session.path_to(root))
    end

    private def settings
      file = SettingsFile.in(root.path)
      return file.settings if file.exist?

      root.confirm(move.folder)
      NoSettings.new
    end
  end
end
