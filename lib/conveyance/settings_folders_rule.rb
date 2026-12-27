# frozen_string_literal: true

module Conveyance
  class SettingsFoldersRule < SettingsRule
    def mistakes(words)
      return ["#{name} needs #{needed}"] if words.empty?

      words.reject(&:folder).map { |word| refusal(word) }
    end

    private def needed = "a folder"

    private def refusal(word) = "#{name} can't have #{word.name}"
  end
end
