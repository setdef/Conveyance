# frozen_string_literal: true

module Conveyance
  class Choice
    attr_reader :root

    def initialize(session:, move:)
      @session = session
      @move = move
      @root = session.project_folder(move.folder)
    end

    def kind = @kind ||= @session.kind_among(listed)

    def language
      kind.language(settings.form(kind, @move), root)
    rescue FileError => error
      raise Unready, error.first_from(@session.path_to(root))
    end

    private def listed
      given = @move.kinds
      given.empty? ? settings.kinds : given
    end

    private def settings = @settings ||= SettingsSearch.new(root:, layouts: @session.layouts(@move.kinds)).settings(@move.folder)
  end
end
