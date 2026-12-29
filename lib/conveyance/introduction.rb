# frozen_string_literal: true

module Conveyance
  class Introduction
    LINES = [
      "Conveyance moves each doc comment onto the signature it documents, and keeps it there.",
      "",
      "  conveyance init   writes down what this project moves",
      "  conveyance move   moves the comments",
      "  conveyance check  lists those that would move, and exits with 1 if there are any",
      "",
      "Every command and flag: conveyance --help",
      "",
      "conveyance: no command was given, so no file changed",
    ].freeze

    private_constant :LINES

    def answer(session)
      LINES.each { |line| session.console.say(line) }
      ExitStatus::PROBLEM
    end
  end
end
