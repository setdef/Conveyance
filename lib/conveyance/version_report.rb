# frozen_string_literal: true

module Conveyance
  class VersionReport
    def lines = ["conveyance #{VERSION}", RUBY_DESCRIPTION]

    def answer(session)
      lines.each { |line| session.console.line(line) }
      ExitStatus::DONE
    end
  end
end
