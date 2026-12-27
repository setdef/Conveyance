# frozen_string_literal: true

module Conveyance
  class SettingsArgument < SettingsEntry
    def name = value

    def to_s = "#{value} outside braces"

    def folder
      path = entry.value.as_string unless entry.ty
      # Pathname makes `.` of an empty string, which is a mistake, and not the root.
      path&.then { it.empty? ? it : Pathname(it).cleanpath.to_s }
    end
  end
end
