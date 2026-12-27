# frozen_string_literal: true

module Conveyance
  class Choice
    attr_reader :root

    def initialize(session:, move:)
      @session = session
      @move = move
      @root = session.project_folder(move.folder)
    end

    def languages
      @session.explaining(root) do
        settings = SettingsSearch.new(root:, layouts: @session.kinds.layouts(@move.kinds)).settings
        # Asked first for every kind, since one that the settings don't list stops the
        # run whatever the command line gives.
        kinds(settings).to_h { |kind| [kind, settings.of(kind)] }.map { |kind, said| said.language(kind, root, form: @move.forms[kind.label]) }
      end
    end

    private def kinds(settings)
      given = @move.kinds
      @session.kinds.chosen(given.empty? ? settings.kinds : given)
    end
  end
end
