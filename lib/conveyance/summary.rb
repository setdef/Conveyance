# frozen_string_literal: true

module Conveyance
  class Summary < Data.define(:console, :quiet)
    def say(text, *below)
      return if quiet

      ["conveyance: #{text}", *below].each { |line| console.say(line) }
    end
  end
end
