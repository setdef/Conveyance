# frozen_string_literal: true

module Conveyance
  class Settings
    RULE = SettingsRule.new(name: "the file", parts: [
      SettingsRule.new(name: "move", parts: [
        SettingsRule.new(name: "rdoc", remedy: "move { rdoc as=markdown } or move { rdoc as=written }", parts: [
          SettingsPropertyRule.new(name: "as", values: %w[markdown written]),
          SettingsFoldersRule.new(name: "from", remedy: "it in braces after rdoc's as, such as { from \"app\" \"lib\" }"),
          SettingsFoldersRule.new(name: "to", remedy: "it in braces after rdoc's as, such as { to \"sig\" }"),
        ]),
        SettingsRule.new(name: "jsdoc", remedy: "move { jsdoc }"),
        SettingsRule.new(name: "doxygen", remedy: "move { doxygen }"),
      ]),
      SettingsPathsRule.new(name: "leave", remedy: "it outside move, on a line of its own, such as leave \"lib/vendor\""),
    ])
  end
end
