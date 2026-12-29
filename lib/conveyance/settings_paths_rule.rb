# frozen_string_literal: true

module Conveyance
  class SettingsPathsRule < SettingsFoldersRule
    def once = ". Write every file and folder after one #{name}, #{example}"

    private def needed = "a file or folder, #{example}"

    private def refusal(word) = "#{super}, only files and folders, #{example}"

    private def example = %(such as #{name} "lib/vendor" "sig/generated")
  end
end
