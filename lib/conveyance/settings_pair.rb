# frozen_string_literal: true

module Conveyance
  class SettingsPair < SettingsEntry
    attr_reader :name

    def initialize(entry, name)
      super(entry)
      @name = name
    end

    def to_s = "#{name}=#{value}"

    def folder? = false
  end
end
