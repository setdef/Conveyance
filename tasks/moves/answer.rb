# frozen_string_literal: true

module Moves
  # A line of a file.
  Place = Data.define(:path, :line) do
    def to_s = "#{path}:#{line}"
  end

  # A move that a run lists: the comment at +from+, on +name+, goes to +to+.
  Move = Data.define(:from, :name, :to) do
    def to_s = "#{from} (#{name})"
  end

  # What the runs of a trial made of a project: the text of each file +after+, the
  # +messages+ of those that stopped at a comment, and the +moves+ of the last one.
  Outcome = Data.define(:after, :messages, :moves)

  # What a run of Conveyance printed, and how it ended: its exit status, or nil
  # when it was still running at the time limit.
  Answer = Data.define(:out, :err, :status) do
    def done? = status == 0

    # Whether StopAfter ended the run.
    def cut_off? = status == 137

    # Whether the run stopped at problems, as issue #2 has it.
    def stopped? = status == 2 && !fault?

    # Whether Conveyance reported a fault of its own.
    def fault? = err.include?("conveyance: a fault in Conveyance:")

    # Each move, or nil for a line that isn't one.
    def moves
      out.lines(chomp: true).map do |line|
        path, number, name, to, below = line.match(/\A(.+?):(\d+): (.+) -> (.+?):(\d+)\z/)&.captures
        Move.new(from: Place.new(path:, line: Integer(number)), name:, to: Place.new(path: to, line: Integer(below))) if path
      end
    end

    # Where the comments are that the run stopped at.
    def problems = err.scan(/^(\S.*?):(\d+): /).map { |path, line| Place.new(path:, line: Integer(line)) }.uniq
  end
end
