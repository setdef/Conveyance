# frozen_string_literal: true

module Conveyance
  class Introduction
    LINES = [
      "Conveyance moves each doc comment onto the signature it documents, and keeps it there.",
      "",
      "  conveyance move   moves the comments",
      "  conveyance check  lists those that would move, and exits with 1 if there are any",
      "",
      "Write what moves in #{Settings::FILE}, such as #{Settings::EXAMPLE}.",
      "For one run, give it on the command line: conveyance move rdoc --as=markdown",
      "",
      "Every command and flag: conveyance --help",
    ].freeze

    private_constant :LINES

    def answer(session)
      LINES.each { |line| session.console.say(line) }
      ExitStatus::PROBLEM
    end
  end
end
