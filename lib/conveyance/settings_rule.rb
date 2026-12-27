# frozen_string_literal: true

module Conveyance
  class SettingsRule < Data.define(:name, :parts)
    def allows?(word) = word.to_s == name

    def mistakes(words) = words.flat_map { |word| mistakes_of(word) } + SettingsRepeat.among(words).map(&:to_s) + gaps(words.map(&:name))

    def missing?(_names) = false

    def to_s = name

    private def mistakes_of(word)
      part = parts.find { |candidate| candidate.allows?(word) }
      part ? part.mistakes(word.words) : ["#{name} can't have #{word}, only #{Series.new(items: parts, word: 'or').to_a.join}"]
    end

    private def gaps(names) = parts.select { |part| part.missing?(names) }.map { |part| "#{name} needs #{part}" }
  end
end
