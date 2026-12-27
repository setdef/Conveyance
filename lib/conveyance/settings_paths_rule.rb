# frozen_string_literal: true

module Conveyance
  class SettingsPathsRule < SettingsFoldersRule
    EXAMPLE = 'such as leave "lib/vendor" "sig/generated"'

    private_constant :EXAMPLE

    private def needed = "a file or folder, #{EXAMPLE}"

    private def advice = ", only files and folders, #{EXAMPLE}"
  end
end
