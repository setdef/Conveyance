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
        # Asked first for every kind, since one that the settings don't list stops the
        # run whatever the command line gives.
        kinds.to_h { |kind| [kind, settings.of(kind)] }.map { |kind, said| said.language(kind, root, form: @move.forms[kind.label]) }
      end
    end

    def project = root.project(leave: settings.left)

    private def settings = @settings ||= SettingsSearch.new(root:, layouts: @session.kinds.layouts(@move.kinds)).settings

    private def kinds
      given = @move.kinds
      @session.kinds.chosen(given.empty? ? settings.kinds : given)
    end
  end
end
