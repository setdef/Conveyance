# frozen_string_literal: true

module Conveyance
  class Tally < Data.define(:number, :noun)
    def self.of(noun, things) = new(number: things.size, noun:)

    def self.comments(moves)
      # A comment that documents two names makes two moves.
      of("doc comment", moves.map { |move| move.comment.place }.uniq)
    end

    def pronoun = (number == 1) ? "it" : "they"

    def to_s = "#{number} #{noun}#{'s' unless number == 1}"
  end
end
