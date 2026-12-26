# frozen_string_literal: true

module Conveyance
  class SettingsFile < ProjectFile
    def self.in(root) = new(root:, file: Settings::FILE)

    def exist?
      explaining do
        # Sees a link that leads nowhere, too.
        File.lstat(full)
        true
      rescue Errno::ENOENT, Errno::ENOTDIR
        false
      end
    end

    def settings = Settings.parse(text)
  end
end
