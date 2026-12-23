# frozen_string_literal: true

module Conveyance
  class Delay < Data.define(:seconds)
    def run(late)
      over = Thread::Queue.new
      # A queue rather than a sleep, so that the end of the block ends the wait
      # without stopping the thread in the middle of a line.
      timer = Thread.new { late.call unless over.deq(timeout: seconds) }
      begin
        yield
      ensure
        over.push(true)
        timer.join
      end
    end
  end
end
