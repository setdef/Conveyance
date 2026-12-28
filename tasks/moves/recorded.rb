# frozen_string_literal: true

require "fileutils"

module Moves
  # Which comments of a real project moved, and where to, as +file+ lists them, a
  # move on each line. A fault that keeps a comment from moving, or that takes it
  # elsewhere, shows against that list. A move that differs is written to +found+,
  # which a person can copy over +file+ after looking at what Conveyance does now.
  Recorded = Data.define(:file, :found) do
    # What is wrong, by the kind of fault.
    def faults(_project, outcome)
      before = File.readlines(file, chomp: true)
      now = outcome.moves.map { |move| "#{move.from} -> #{move.to}" }
      gone, came = before - now, now - before
      write(now) unless gone.empty? && came.empty?
      {
        "#{gone.size} comments don't move as they did, and #{found} lists what moves now" => gone,
        "#{came.size} comments move that #{file} doesn't list, and #{found} lists what moves now" => came,
      }.reject { |_kind, moves| moves.empty? }
    end

    private def write(moves)
      FileUtils.mkdir_p(File.dirname(found))
      File.write(found, moves.map { |move| "#{move}\n" }.join)
    end
  end
end
