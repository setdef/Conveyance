# frozen_string_literal: true

module Moves
  # The lines of a file before and after a move, side by side. What isn't a comment
  # that moved has to be there after the move as it was before.
  class Alignment
    # Other lines of the file changed.
    class Broken < StandardError; end

    def initialize(before, after)
      @before, @after = [before, after].map { |text| text.delete_prefix("\uFEFF").lines }
    end

    # The lines that came in above each line of the file as it was, by its number.
    def added
      found = {}
      number = 1
      @after.each { |line| (line == @before[number - 1]) ? number += 1 : (found[number] ||= []) << line }
      raise Broken, "line #{number} is gone: #{@before[number - 1]}" if number <= @before.size

      found
    end

    # What is left in the place of each comment, by the number of its first line.
    # +heights+ has how many lines each has, by the same number.
    def left(heights)
      comments = heights.sort
      first, *others = code_around(comments)
      raise Broken, "the lines above the first comment changed" unless @after.first(first.size) == first

      place = first.size
      comments.zip(others).to_h do |(number, _height), code|
        from = place
        at = place_of(code, from, last: code.equal?(others.last))
        place = at + code.size
        [number, @after[from...at]]
      end
    end

    # The lines above the first comment, between two comments, and below the last.
    private def code_around(comments)
      starts = comments.map { |number, _height| number - 1 }
      ends = comments.map { |number, height| number - 1 + height }
      [0, *ends].zip([*starts, @before.size]).map { |from, to| @before[from...to] }
    end

    # Where +code+ is, at +from+ or below. The last of a file is at its end.
    private def place_of(code, from, last:)
      bottom = @after.size - code.size
      ((last ? bottom : from)..bottom).find { |place| place >= from && @after[place, code.size] == code } || raise(Broken, "these lines changed:\n#{code.first(5).join}")
    end
  end
end
