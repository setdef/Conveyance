# frozen_string_literal: true

module Conveyance
  class SettingsPropertyRule < Data.define(:name, :values)
    include SettingsPart

    def allows?(word) = texts.include?(word.to_s)

    def required? = true

    def mistakes(_words) = []

    def to_s = texts.join(" or ")

    private def texts = values.map { |value| "#{name}=#{value}" }
  end
end
