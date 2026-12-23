# frozen_string_literal: true

module Conveyance
  class Tally < Data.define(:number, :noun)
    def self.comments(moves)
      # A comment that documents two names makes two moves.
      new(number: moves.map { |move| move.comment.place }.uniq.size, noun: "doc comment")
    end

    def to_s = "#{number} #{noun}#{'s' unless number == 1}"
  end
end
