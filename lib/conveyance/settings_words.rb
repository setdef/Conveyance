# frozen_string_literal: true

module Conveyance
  class Settings
    RULE = SettingsRule.new(name: "the file", parts: [
      SettingsRule.new(name: "move", parts: [
        SettingsRule.new(name: "rdoc", parts: [
          SettingsPropertyRule.new(name: "as", values: %w[markdown written]),
          SettingsFoldersRule.new(name: "from"),
          SettingsFoldersRule.new(name: "to"),
        ]),
        SettingsRule.new(name: "jsdoc"),
        SettingsRule.new(name: "doxygen"),
      ]),
      SettingsPathsRule.new(name: "leave"),
    ])
  end
end
