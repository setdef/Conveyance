# frozen_string_literal: true

module Conveyance
  class Progress
    def initialize(console:, delay:, shown:)
      @console = console
      @delay = delay
      @shown = shown
      @step = "reading the project"
      @late = false
    end

    def watch
      @delay.run(-> { announce }) { yield self }
    end

    def doing(step)
      @step = step
      say if @late
    end

    private def announce
      @late = true
      say
    end

    private def say
      @console.note("conveyance: #{@step}") if @shown
    end
  end
end
