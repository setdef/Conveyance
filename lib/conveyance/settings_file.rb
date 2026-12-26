# frozen_string_literal: true

module Conveyance
  class SettingsFile < ProjectFile
    def self.in(root) = new(root:, file: Settings::FILE)

    def settings = Settings.parse(text)
  end
end
