# frozen_string_literal: true

module Conveyance
  class SettingsArgument < SettingsEntry
    def name = value

    def to_s = "#{value} outside braces"

    def folder? = !entry.ty && entry.value.is_string
  end
end
