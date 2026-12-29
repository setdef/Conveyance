# frozen_string_literal: true

module Conveyance
  class Listing < Data.define(:console, :from)
    def moves(moves)
      moves.sort_by.with_index { |move, order| [move.comment.place, order] }.flat_map { |move| move.lines_from(from) }.each { |line| console.line(line) }
    end

    def revealed(moves) = Disclosure.new(moves:).lines.each { |line| console.say("conveyance: #{line}") }

    def problems(problems) = problems.each { |problem| console.say(problem.line_from(from)) }
  end
end
