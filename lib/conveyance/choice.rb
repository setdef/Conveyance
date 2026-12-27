# frozen_string_literal: true

module Conveyance
  class Choice
    attr_reader :root

    def initialize(session:, move:)
      @session = session
      @move = move
      @root = session.project_folder(move.folder)
    end

    def kind = @kind ||= @session.kinds.only(listed)

    def language
      @session.explaining(root) do
        # Asked first, since a kind that the settings don't list stops the run
        # whatever the command line gives.
        listed = settings.of(kind)
        kind.language(@move.forms[kind.label] || listed.form, root, listed.folders)
      end
    end

    private def listed
      given = @move.kinds
      given.empty? ? settings.kinds : given
    end

    private def settings = @settings ||= SettingsSearch.new(root:, layouts: @session.kinds.layouts(@move.kinds)).settings
  end
end
