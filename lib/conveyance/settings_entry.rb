# frozen_string_literal: true

module Conveyance
  class SettingsEntry
    def self.of(entry) = entry.name&.then { |key| SettingsPair.new(entry, key.value) } || SettingsArgument.new(entry)

    def initialize(entry)
      @entry = entry
    end

    def value = "#{entry.ty&.then { |type| "(#{type.value})" }}#{entry.value}"

    def words = []

    def folder = entry.value.as_string.to_s

    private attr_reader :entry
  end
end
