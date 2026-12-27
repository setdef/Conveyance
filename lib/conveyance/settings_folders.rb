# frozen_string_literal: true

module Conveyance
  class SettingsFolders < Data.define(:name)
    def allows?(word) = word.to_s == name

    def mistakes(words)
      return ["#{name} needs a folder"] if words.empty?

      words.reject(&:folder?).map { |word| "#{name} can't have #{word.name}" }
    end

    def missing?(_names) = false

    def to_s = name
  end
end
