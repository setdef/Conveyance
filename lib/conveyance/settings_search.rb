# frozen_string_literal: true

module Conveyance
  class SettingsSearch < Data.define(:root, :layouts)
    def settings
      file = SettingsFile.in(root.path)
      return file.settings if file.exist?

      root.confirm(layouts)
      NoSettings.new
    end
  end
end
