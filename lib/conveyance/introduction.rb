# frozen_string_literal: true

module Conveyance
  class Introduction
    LINES = [
      "Conveyance moves each doc comment onto the signature it documents, and keeps it there.",
      "",
      "  conveyance move rdoc --as=markdown   moves the comments that RDoc documents",
      "  conveyance check rdoc --as=markdown  lists those that would move, and exits with 1 if there are any",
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
