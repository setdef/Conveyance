# frozen_string_literal: true

module Conveyance
  class SettingsProperty < SettingsEntry
    attr_reader :name

    def initialize(entry, name)
      super(entry)
      @name = name
    end

    def to_s = "#{name}=#{value}"

    def folder = nil
  end
end
