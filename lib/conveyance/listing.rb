# frozen_string_literal: true

module Conveyance
  class Listing < Data.define(:console, :from)
    def moves(moves) = moves.sort_by.with_index { |move, order| [move.comment.place, order] }.flat_map { |move| move.lines_from(from) }.each { |line| console.line(line) }

    def revealed(moves) = Disclosure.new(moves:).lines.each { |line| note(line) }

    def problems(problems) = problems.each { |problem| console.say(problem.line_from(from)) }

    def omissions(omissions) = omissions.each { |omission| note(omission.line_from(from)) }

    def settings(block)
      note("wrote #{Path.new(file: Settings::FILE).from(from)}:")
      block.to_s.each_line(chomp: true) { |line| console.say(line) }
    end

    def note(text) = console.say("conveyance: #{text}")
  end
end
