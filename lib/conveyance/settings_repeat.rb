# frozen_string_literal: true

module Conveyance
  class SettingsRepeat < Data.define(:name, :times)
    ADVICE = { "leave" => ". Write every file and folder after one leave, such as leave \"lib/vendor\" \"sig/generated\"" }.freeze

    private_constant :ADVICE

    def self.among(names) = names.tally.reject { |_name, times| times == 1 }.map { |name, times| new(name:, times:) }

    def to_s = "#{name} is there #{times} times#{ADVICE[name]}"
  end
end
