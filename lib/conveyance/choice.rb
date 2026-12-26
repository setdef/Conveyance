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
      @session.explaining(root) { kind.language(settings.form(kind, @move), root) }
    end

    private def listed
      given = @move.kinds
      given.empty? ? settings.kinds : given
    end

    private def settings = @settings ||= SettingsSearch.new(root:, layouts: @session.kinds.layouts(@move.kinds)).settings
  end
end
