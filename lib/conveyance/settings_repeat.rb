# frozen_string_literal: true

module Conveyance
  class SettingsRepeat < Data.define(:name, :times)
    def self.among(words) = words.map(&:name).tally.reject { |_name, times| times == 1 }.map { |name, times| new(name:, times:) }

    def to_s = "#{name} is there #{times} times"
  end
end
