# frozen_string_literal: true

module Conveyance
  class SettingsFoldersRule < SettingsRule
    def mistakes(words)
      return ["#{name} needs a folder"] if words.empty?

      words.reject(&:folder).map { |word| "#{name} can't have #{word.name}" }
    end
  end
end
