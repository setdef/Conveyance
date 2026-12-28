# frozen_string_literal: true

module Conveyance
  class StuckComments < Data.define(:stuck, :places)
    def to_s = "#{stuck.size} of #{Tally.of('doc comment', places)} can't be placed"
  end
end
