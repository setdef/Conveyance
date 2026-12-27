# frozen_string_literal: true

module Conveyance
  class Moving
    def initialize(kinds:, move:, root:)
      @kinds = kinds
      @given = move.kinds
      @forms = move.forms
      @root = root
    end

    def left = settings.left

    def languages
      # Asked first for every kind, since one that the settings don't list stops the
      # run whatever the command line gives.
      chosen = @kinds.chosen(@given.empty? ? settings.kinds : @given).to_h { |kind| [kind, settings.of(kind)] }
      chosen.map { |kind, said| kind.language(@forms[kind.label] || said.form, @root, said.folders) }
    end

    private def settings = @settings ||= SettingsSearch.new(root: @root, layouts: @kinds.layouts(@given)).settings
  end
end
