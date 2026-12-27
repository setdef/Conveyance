# frozen_string_literal: true

module Conveyance
  class SettingsRule < Data.define(:name, :parts)
    def initialize(name:, parts: []) = super

    def allows?(word) = word.to_s == name

    def required? = false

    def mistakes(words)
      names = words.map(&:name)
      words.flat_map { |word| mistakes_of(word) } + SettingsRepeat.among(names).map(&:to_s) + missing(names)
    end

    def to_s = name

    private def mistakes_of(word)
      part = parts.find { |candidate| candidate.allows?(word) }
      part ? part.mistakes(word.words) : [SettingsStray.new(rule: self, word:).to_s]
    end

    private def missing(names) = parts.filter_map { |part| "#{name} needs #{part}" if part.required? && !names.include?(part.name) }
  end
end
