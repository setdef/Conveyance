# frozen_string_literal: true

module Conveyance
  class VersionReport
    def lines = ["conveyance #{VERSION}", RUBY_DESCRIPTION]

    def answer(console)
      lines.each { |line| console.line(line) }
      ExitStatus::DONE
    end
  end
end
