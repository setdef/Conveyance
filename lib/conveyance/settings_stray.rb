# frozen_string_literal: true

module Conveyance
  class SettingsStray < Data.define(:rule, :word)
    def to_s = "#{rule} can't have #{word}#{advice if rule.parts.any?}"

    private def advice
      # The word's own rule can be in any other part of the file.
      remedy = Settings::RULE.remedies[word.name]
      remedy ? ". Write #{remedy}" : ", only #{Series.new(items: rule.parts, word: 'or').to_a.join}"
    end
  end
end
