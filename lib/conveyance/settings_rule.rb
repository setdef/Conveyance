# frozen_string_literal: true

module Conveyance
  class SettingsRule < Data.define(:name, :remedy, :parts)
    include SettingsPart

    def initialize(name:, remedy: nil, parts: []) = super

    def allows?(word) = word.to_s == name

    def remedies = parts.map(&:remedies).reduce({ name => remedy }.compact, :merge)

    def mistakes(words)
      there = words.map { |word| parts.find { |part| part.allows?(word) } }
      words.zip(there).flat_map { |word, part| mistakes_of(word, part) } + SettingsRepeat.among(there.compact).map(&:to_s) + missing(there)
    end

    def to_s = name

    private def mistakes_of(word, part) = part ? part.mistakes(word.words) : [SettingsStray.new(rule: self, word:).to_s]

    private def missing(there) = (parts.select(&:required?) - there).map { |part| "#{name} needs #{part}" }
  end
end
