# frozen_string_literal: true

module Conveyance
  class SettingsPathsRule < SettingsRule
    EXAMPLE = 'such as leave "lib/vendor" "sig/generated"'

    private_constant :EXAMPLE

    def mistakes(words)
      return ["#{name} needs a file or folder, #{EXAMPLE}"] if words.empty?

      words.reject(&:folder).map { |word| "#{name} can't have #{word.name}, only files and folders, #{EXAMPLE}" }
    end
  end
end
