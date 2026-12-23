# frozen_string_literal: true

module Conveyance
  class Mistake < Data.define(:message)
    # A mistake that usage-lib raises, by its message.
    def self.refused(refusal)
      return Mistake.new(message: "-C needs a folder after it") if refusal.end_with?("requires an argument")

      unexpected(refusal.delete_prefix("unexpected word: "))
    end

    def self.valued(word) = Mistake.new(message: "#{word[/[^=]*/]} takes no value, so leave out what follows the =")

    def self.unexpected(word)
      return Mistake.new(message: "there is no #{word} flag. To see what would move, run conveyance --check") if %w[-n --dry-run].include?(word)
      return Mistake.new(message: "unknown flag: #{word}") if word.start_with?("-")

      Mistake.new(message: "#{word} isn't a flag. Conveyance works on a whole project; choose which with -C")
    end

    def answer(session)
      session.console.say("conveyance: #{message}. Run conveyance --help to see how to use it.")
      ExitStatus::PROBLEM
    end
  end
end
