# frozen_string_literal: true

module Conveyance
  class Question < Data.define(:text, :answers, :console)
    def answer_from(input)
      loop do
        console.prompt(text)
        line = input.gets
        break unless line

        answer = answers[line.scrub.strip.downcase]
        break answer if answer
      end
    rescue IOError, SystemCallError
      nil
    end
  end
end
