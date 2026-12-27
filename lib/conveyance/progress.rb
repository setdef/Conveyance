# frozen_string_literal: true

module Conveyance
  class Progress < Data.define(:console, :shown)
    def doing(step)
      console.note("conveyance: #{step}") if shown
    end
  end
end
