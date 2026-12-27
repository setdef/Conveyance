# frozen_string_literal: true

module Conveyance
  class Choice
    attr_reader :root, :selection

    def initialize(session:, move:)
      @session = session
      @move = move
      @root = session.project_folder(move.folder)
      # A path that isn't there is a mistake on the command line, which stops the
      # run before the project is read.
      @selection = session.selection(move.paths, root)
    end

    def planning = Planning.new(languages:, project: root.project(leave: settings.left), selection:)

    private def languages
      @session.explaining(root) do
        # Asked first for every kind, since one that the settings don't list stops the
        # run whatever the command line gives.
        kinds.to_h { |kind| [kind, settings.of(kind)] }.map { |kind, said| kind.language(@move.forms[kind.label] || said.form, root, said.folders) }
      end
    end

    private def settings = @settings ||= SettingsSearch.new(root:, layouts: @session.kinds.layouts(@move.kinds)).settings

    private def kinds
      given = @move.kinds
      @session.kinds.chosen(given.empty? ? settings.kinds : given)
    end
  end
end
