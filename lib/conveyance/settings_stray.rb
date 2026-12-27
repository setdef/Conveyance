# frozen_string_literal: true

module Conveyance
  class SettingsStray < Data.define(:rule, :word)
    def to_s = "#{rule} can't have #{word}#{choice}"

    private def choice = (", only #{Series.new(items: rule.parts, word: 'or').to_a.join}" if rule.parts.any?)
  end
end
