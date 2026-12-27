# frozen_string_literal: true

module Conveyance
  class SettingsArgument < SettingsEntry
    def name = value

    def to_s = "#{value} outside braces"
  end
end
