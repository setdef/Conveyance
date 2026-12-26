# frozen_string_literal: true

module Conveyance
  class Prompt < Data.define(:input, :console, :seconds)
    def initialize(input:, console:, seconds: 120) = super

    def ask(question, answers)
      return unless input.tty? && console.tty?

      # A thread, since Windows calls a console readable as soon as a key is
      # pressed, so that waiting for that and then reading a line can't end in
      # time. One that gets no line is left to end with the program.
      asking = Thread.new { Question.new(text: question, answers:, console:).answer_from(input) }
      answer = asking.join(seconds)&.value
      # The message that follows then starts on a line of its own.
      console.say("") unless answer
      answer
    end
  end
end
