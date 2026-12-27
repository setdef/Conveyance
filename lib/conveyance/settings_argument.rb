# frozen_string_literal: true

module Conveyance
  class SettingsArgument < SettingsEntry
    def name = value

    def to_s = "#{value} outside braces"

    def folder = (entry.value.as_string unless entry.ty)
  end
end
