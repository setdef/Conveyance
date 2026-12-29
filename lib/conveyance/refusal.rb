# frozen_string_literal: true

module Conveyance
  class Refusal < Data.define(:reason, :command, :commands)
    # What usage-lib says of a word that isn't one of the choices.
    CHOICE = /\AInvalid choice for (?<choice>arg kind|option as): (?<word>.*), expected one of (?<words>.*)/m

    CHOICES = { "arg kind" => "a kind of comment. The kinds", "option as" => "a form. The forms" }.freeze

    private_constant :CHOICE, :CHOICES

    def to_s
      choice, word, words = reason.match(CHOICE)&.captures
      return unexpected(reason.delete_prefix("unexpected word: ")) unless word
      # usage-lib takes an unknown flag for a kind.
      return unexpected(word) if choice == "arg kind" && word.start_with?("-")

      "#{shown(word)} isn't #{CHOICES[choice]}: #{words}"
    end

    private def shown(word) = word.empty? ? "an empty word" : word

    private def unexpected(word)
      return "--check is a command now: conveyance check rdoc --as=markdown" if word[/[^=]*/] == "--check"
      return "#{command || 'conveyance'} has no #{word} flag" if word.start_with?("-")

      "#{shown(word)} isn't a command. The commands: #{commands.join(', ')}"
    end
  end
end
