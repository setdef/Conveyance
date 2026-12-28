# frozen_string_literal: true

module Conveyance
  class StuckComments < Data.define(:stuck, :places)
    def to_s = "#{stuck.size} of #{Tally.of('doc comment', places)} can't move#{wait}"

    private def wait
      return "" if stuck == places

      ", and this version moves the others only once #{Tally.of('doc comment', stuck).pronoun} can"
    end
  end
end
