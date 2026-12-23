# frozen_string_literal: true

module Conveyance
  class Tally < Data.define(:number, :noun)
    # A comment that documents two names makes two moves.
    def self.comments(moves) = new(number: moves.map { |move| move.comment.place }.uniq.size, noun: "doc comment")

    def to_s = "#{number} #{noun}#{'s' unless number == 1}"
  end
end
