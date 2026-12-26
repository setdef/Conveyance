# frozen_string_literal: true

module Conveyance
  class Disclosure < Data.define(:moves)
    def lines = comments.group_by(&:revealed).except("").map { |sentence, alike| format(sentence, Tally.of("doc comment", alike)) }

    # A comment that documents two names makes two moves.
    private def comments = moves.map(&:comment).uniq(&:place)
  end
end
