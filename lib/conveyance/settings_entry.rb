# frozen_string_literal: true

module Conveyance
  class SettingsEntry
    def self.of(entry) = entry.name&.then { |key| SettingsProperty.new(entry, key.value) } || SettingsArgument.new(entry)

    def initialize(entry)
      @entry = entry
    end

    def value = "#{entry.ty&.then { |type| "(#{type.value})" }}#{entry.value}"

    def words = []

    private attr_reader :entry
  end
end
