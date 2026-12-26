# frozen_string_literal: true

module Conveyance
  class SettingsProperty < Data.define(:name, :values)
    def allows?(word) = texts.include?(word.to_s)

    def mistakes(_words) = []

    def missing?(names) = !names.include?(name)

    def to_s = texts.join(" or ")

    private def texts = values.map { |value| "#{name}=#{value}" }
  end
end
