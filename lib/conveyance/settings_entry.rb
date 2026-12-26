# frozen_string_literal: true

module Conveyance
  class SettingsEntry
    def initialize(entry)
      @entry = entry
      @key = entry.name&.value
    end

    def name = @key || value

    def value = "#{@entry.ty&.then { |type| "(#{type.value})" }}#{@entry.value}"

    def to_s = @key ? "#{@key}=#{value}" : "#{value} outside braces"

    def words = []
  end
end
