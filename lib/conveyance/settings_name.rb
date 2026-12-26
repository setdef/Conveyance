# frozen_string_literal: true

module Conveyance
  class SettingsName < Data.define(:name)
    def allows?(word) = word.to_s == name

    def mistakes(words) = words.map { |word| "#{name} can't have #{word}" }

    def missing?(_names) = false

    def to_s = name
  end
end
