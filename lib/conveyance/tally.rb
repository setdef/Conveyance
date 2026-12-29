# frozen_string_literal: true

module Conveyance
  class Tally < Data.define(:number, :noun)
    def self.of(noun, things) = new(number: things.size, noun:)

    def self.comments(things) = of("doc comment", things)

    def pronoun = (number == 1) ? "it" : "they"

    def to_s = "#{number} #{noun}#{'s' unless number == 1}"
  end
end
