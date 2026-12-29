# frozen_string_literal: true

module Conveyance
  class Disclosure < Data.define(:moves)
    def lines = moves.map(&:comment).group_by(&:revealed).except("").map { |sentence, alike| format(sentence, Tally.of("doc comment", alike)) }
  end
end
