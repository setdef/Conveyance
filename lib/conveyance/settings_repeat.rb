# frozen_string_literal: true

module Conveyance
  class SettingsRepeat < Data.define(:part, :times)
    def self.among(parts) = parts.tally.reject { |_part, times| times == 1 }.map { |part, times| new(part:, times:) }

    def to_s = "#{part.name} is there #{times} times#{part.once}"
  end
end
