# frozen_string_literal: true

module Conveyance
  class Mistake < Data.define(:message, :command)
    def answer(session)
      session.console.say("conveyance: #{message}. Run #{['conveyance help', command].compact.join(' ')} to see more")
      ExitStatus::PROBLEM
    end
  end
end
